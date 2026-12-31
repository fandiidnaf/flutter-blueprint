#!/usr/bin/env python3
"""Shared Stop-hook guard and circuit breaker for Antigravity & Claude Code.

Invokes scripts/loop/verify.sh fast and translates exit code/output into the
target harness JSON protocol without risking infinite continuation loops.
"""
import argparse
import hashlib
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path


def emit_allow(harness: str, stderr_msg: str = "") -> None:
    if stderr_msg:
        print(stderr_msg, file=sys.stderr)
    if harness == "antigravity":
        print(json.dumps({"decision": "allow"}))
    else:
        print("{}")
    sys.exit(0)


def emit_continue(harness: str, reason: str) -> None:
    if harness == "antigravity":
        print(json.dumps({"decision": "continue", "reason": reason}))
    else:
        print(json.dumps({"decision": "block", "reason": reason}))
    sys.exit(0)


def resolve_repo_root(payload: dict, script_dir: Path) -> Path:
    candidates = []
    cwd = payload.get("cwd")
    if isinstance(cwd, str) and cwd:
        candidates.append(Path(cwd))
    ws = payload.get("workspacePaths")
    if isinstance(ws, list):
        for p in ws:
            if isinstance(p, str) and p:
                candidates.append(Path(p))
    # Fallback: scripts/loop/adapters -> repo root
    candidates.append(script_dir.parents[2])

    for cand in candidates:
        if cand.is_dir():
            res = subprocess.run(
                ["git", "-C", str(cand), "rev-parse", "--show-toplevel"],
                stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL,
                text=True,
            )
            if res.returncode == 0 and res.stdout.strip():
                return Path(res.stdout.strip())
    return candidates[-1]


def diff_fingerprint(repo_root: Path) -> str:
    h = hashlib.sha256()
    for cmd in (
        ["git", "-C", str(repo_root), "status", "--porcelain"],
        ["git", "-C", str(repo_root), "diff", "HEAD"],
    ):
        res = subprocess.run(
            cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=False
        )
        h.update(res.stdout or b"")
    untracked = subprocess.run(
        ["git", "-C", str(repo_root), "ls-files", "--others", "--exclude-standard"],
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True,
    )
    for rel in sorted(p for p in untracked.stdout.splitlines() if p):
        fp = repo_root / rel
        if fp.is_file():
            try:
                st = fp.stat()
                h.update(f"{rel}:{st.st_size}:{int(st.st_mtime)}".encode("utf-8"))
            except OSError:
                continue
    return h.hexdigest()[:16]


def load_state(path: Path) -> dict:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def save_state(path: Path, data: dict) -> None:
    try:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data), encoding="utf-8")
    except OSError:
        pass


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--harness", choices=("antigravity", "claude"), required=True)
    args = parser.parse_args()
    harness = args.harness

    try:
        raw = sys.stdin.read().strip()
        payload = json.loads(raw) if raw else {}
        if not isinstance(payload, dict):
            payload = {}
    except ValueError:
        payload = {}

    if os.environ.get("LOOP_SKIP") == "1":
        emit_allow(harness, "[loop] skipped via LOOP_SKIP=1")

    script_dir = Path(__file__).resolve().parent
    repo_root = resolve_repo_root(payload, script_dir)
    verify_script = repo_root / "scripts" / "loop" / "verify.sh"

    if not verify_script.is_file():
        emit_allow(harness, f"[loop] missing verify script: {verify_script}")

    # Guard against unsafe or non-normal terminations.
    if harness == "antigravity":
        term_reason = payload.get("terminationReason", "NO_TOOL_CALL")
        if term_reason != "NO_TOOL_CALL":
            emit_allow(harness)
        if payload.get("fullyIdle") is False:
            emit_allow(harness)
        continuation_active = bool(payload.get("continuationActive", False))
        session_id = str(payload.get("conversationId") or "default")
    else:
        continuation_active = bool(payload.get("stop_hook_active", False))
        session_id = str(payload.get("session_id") or "default")

    try:
        max_attempts = max(1, int(os.environ.get("LOOP_MAX_ATTEMPTS", "3")))
    except ValueError:
        max_attempts = 3

    repo_hash = hashlib.sha256(str(repo_root).encode("utf-8")).hexdigest()[:12]
    safe_session = "".join(c if c.isalnum() or c in "-_" else "_" for c in session_id)[:48]
    state_dir = Path(os.environ.get("LOOP_STATE_DIR") or (Path(tempfile.gettempdir()) / "loop-state"))
    state_file = state_dir / f"{harness}-{repo_hash}-{safe_session}.json"

    state = load_state(state_file)
    fp = diff_fingerprint(repo_root)

    if state.get("fingerprint") == fp and continuation_active:
        prev_attempts = int(state.get("attempts", 0))
    elif not continuation_active:
        prev_attempts = 0
    else:
        prev_attempts = int(state.get("attempts", 0))

    if prev_attempts >= max_attempts:
        msg = (
            f"[loop] Escalation: verify.sh fast failed {prev_attempts}/{max_attempts} "
            f"attempts for diff {fp}. Stopping automatic retries; please inspect manually."
        )
        save_state(state_file, {"attempts": prev_attempts, "fingerprint": fp, "escalated": True})
        emit_allow(harness, msg)

    # Run core verification script (stdout/stderr captured so stdout stays pure JSON).
    res = subprocess.run(
        ["bash", str(verify_script), "fast"],
        cwd=str(repo_root),
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
    )

    if res.returncode == 0:
        save_state(state_file, {"attempts": 0, "fingerprint": fp, "escalated": False})
        # Surface any non-blocking anti-gaming warnings on stderr only.
        if res.stderr.strip():
            print(res.stderr.strip(), file=sys.stderr)
        emit_allow(harness)

    new_attempts = prev_attempts + 1
    save_state(state_file, {"attempts": new_attempts, "fingerprint": fp, "escalated": new_attempts >= max_attempts})

    combined = "\n".join(part.strip() for part in (res.stderr, res.stdout) if part and part.strip())
    if len(combined) > 3500:
        combined = combined[:3500] + "\n... (truncated)"

    if new_attempts >= max_attempts:
        msg = (
            f"[loop] Escalation: verification still failing after {new_attempts}/{max_attempts} "
            f"attempt(s). Allowing stop without auto-revert.\n{combined}"
        )
        emit_allow(harness, msg)

    reason = (
        f"Loop verification failed (attempt {new_attempts}/{max_attempts}). "
        f"Fix the issues below and re-verify (do not suppress rules or skip tests):\n\n{combined}"
    )
    emit_continue(harness, reason)


if __name__ == "__main__":
    main()
