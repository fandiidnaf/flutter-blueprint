#!/usr/bin/env bash
# Anti-reward-hacking & secret scanner for git diffs.
# Usage: anti_gaming.sh [--mode=warn|commit|full] [--staged]
#
# Strictly separated override flags:
#   LOOP_ALLOW_SUPPRESS=1      Allow newly added lint suppressions only
#   LOOP_ALLOW_TEST_REMOVAL=1  Allow skipped/solo tests or net deleted assertions only
#   LOOP_ALLOW_SECRET_FP=1     Last-resort override for verified false-positive secrets
#                              (emits loud warning; prefer .gitleaksignore / inline allowlist)
# Neither LOOP_ALLOW_SUPPRESS nor LOOP_ALLOW_TEST_REMOVAL ever disables secret scanning.
set -euo pipefail

MODE="warn"
STAGED=0

for arg in "$@"; do
  case "$arg" in
    --mode=*) MODE="${arg#--mode=}" ;;
    --staged) STAGED=1 ;;
    *)
      echo "Usage: anti_gaming.sh [--mode=warn|commit|full] [--staged]" >&2
      exit 2
      ;;
  esac
done

if [ "${LOOP_SKIP:-0}" = "1" ]; then
  echo "[loop] anti_gaming skipped via LOOP_SKIP=1" >&2
  exit 0
fi

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  exit 0
fi

ROOT_DIR="$(git rev-parse --show-toplevel)"
cd "$ROOT_DIR"

ALLOW_SUPPRESS="${LOOP_ALLOW_SUPPRESS:-0}"
ALLOW_TEST_REMOVAL="${LOOP_ALLOW_TEST_REMOVAL:-0}"
ALLOW_SECRET_FP="${LOOP_ALLOW_SECRET_FP:-0}"

# Run gitleaks on staged changes if installed and in staged mode.
# Never bypassed by LOOP_ALLOW_SUPPRESS or LOOP_ALLOW_TEST_REMOVAL.
GITLEAKS_FAILED=0
if [ "$STAGED" -eq 1 ] && command -v gitleaks >/dev/null 2>&1; then
  if ! gitleaks protect --staged --no-banner --redact >/dev/null 2>&1; then
    if [ "$ALLOW_SECRET_FP" = "1" ]; then
      echo "[loop] WARN: gitleaks secret finding bypassed via LOOP_ALLOW_SECRET_FP=1 — verify manually and prefer .gitleaksignore." >&2
    else
      echo "[loop] BLOCK: gitleaks detected potential secret(s) in staged changes." >&2
      GITLEAKS_FAILED=1
    fi
  fi
fi

python3 - "$MODE" "$STAGED" "$GITLEAKS_FAILED" "$ALLOW_SUPPRESS" "$ALLOW_TEST_REMOVAL" "$ALLOW_SECRET_FP" <<'PY'
import os
import re
import subprocess
import sys

mode = sys.argv[1]
staged = sys.argv[2] == "1"
gitleaks_failed = sys.argv[3] == "1"
allow_suppress = sys.argv[4] == "1"
allow_test_removal = sys.argv[5] == "1"
allow_secret_fp = sys.argv[6] == "1"

def run(cmd):
    return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)

def resolve_commit(ref):
    if not ref:
        return None
    # Always append ^{commit} so unreachable 40-char SHAs fail validation.
    res = run(["git", "rev-parse", "--verify", f"{ref}^{{commit}}"])
    if res.returncode == 0:
        sha = res.stdout.strip()
        return sha or None
    return None

def is_all_zero(sha):
    return bool(sha) and set(sha) == {"0"}

def has_dirty_working_tree():
    return bool(run(["git", "status", "--porcelain"]).stdout.strip())

def collect_full_mode_diff():
    in_ci = os.environ.get("CI") == "true" or os.environ.get("GITHUB_ACTIONS") == "true"
    head_sha = resolve_commit("HEAD")
    if not head_sha:
        # Repo without an initial commit.
        diff_txt = run(["git", "diff", "--cached", "-U0", "--diff-filter=ACMR"]).stdout
        untracked_files = [
            p for p in run(["git", "ls-files", "--others", "--exclude-standard"]).stdout.splitlines() if p
        ]
        return diff_txt, untracked_files

    explicit_base = (os.environ.get("LOOP_BASE_SHA") or os.environ.get("GITHUB_BASE_SHA") or "").strip()
    dirty_local = (not in_ci) and has_dirty_working_tree()
    untracked_local = (
        [p for p in run(["git", "ls-files", "--others", "--exclude-standard"]).stdout.splitlines() if p]
        if dirty_local
        else []
    )
    local_diff = (
        run(["git", "diff", "HEAD", "-U0", "--diff-filter=ACMR"]).stdout if dirty_local else ""
    )

    if explicit_base:
        if is_all_zero(explicit_base):
            print(
                "[loop] WARN (anti-gaming): explicit base SHA is all-zero; trying fallback refs.",
                file=sys.stderr,
            )
        else:
            resolved_explicit = resolve_commit(explicit_base)
            if resolved_explicit:
                if resolved_explicit == head_sha:
                    # Honor valid explicit base equal to HEAD; never fall back to HEAD~1.
                    return local_diff, untracked_local
                base_diff = run(
                    ["git", "diff", f"{resolved_explicit}...HEAD", "-U0", "--diff-filter=ACMR"]
                ).stdout
                return (base_diff + "\n" + local_diff) if local_diff else base_diff, untracked_local
            print(
                f"[loop] WARN (anti-gaming): explicit base '{explicit_base}' is unreachable; trying fallback refs.",
                file=sys.stderr,
            )

    candidates = []
    base_ref = os.environ.get("GITHUB_BASE_REF", "").strip()
    if base_ref:
        candidates.append(f"origin/{base_ref}")
    candidates.extend(["@{upstream}", "origin/main", "main"])

    for cand in candidates:
        resolved = resolve_commit(cand)
        if not resolved:
            continue
        if resolved == head_sha:
            if dirty_local:
                return local_diff, untracked_local
            return "", []
        base_diff = run(["git", "diff", f"{resolved}...HEAD", "-U0", "--diff-filter=ACMR"]).stdout
        return (base_diff + "\n" + local_diff) if local_diff else base_diff, untracked_local

    # Never silently fall back to empty `git diff HEAD` in CI.
    if dirty_local:
        return local_diff, untracked_local
    if resolve_commit("HEAD~1"):
        print(
            "[loop] WARN (anti-gaming): no base ref resolved; falling back to HEAD~1...HEAD.",
            file=sys.stderr,
        )
        return run(["git", "diff", "HEAD~1...HEAD", "-U0", "--diff-filter=ACMR"]).stdout, []

    print(
        "[loop] WARN (anti-gaming): no base ref resolved and repository has only 1 commit; skipping diff scan.",
        file=sys.stderr,
    )
    return "", []

has_head = resolve_commit("HEAD") is not None

if staged:
    diff_out = run(["git", "diff", "--cached", "-U0", "--diff-filter=ACMR"]).stdout
    untracked = []
elif mode == "full":
    diff_out, untracked = collect_full_mode_diff()
elif has_head:
    diff_out = run(["git", "diff", "HEAD", "-U0", "--diff-filter=ACMR"]).stdout
    untracked = [
        p for p in run(["git", "ls-files", "--others", "--exclude-standard"]).stdout.splitlines() if p
    ]
else:
    diff_out = run(["git", "diff", "--cached", "-U0", "--diff-filter=ACMR"]).stdout
    untracked = [
        p for p in run(["git", "ls-files", "--others", "--exclude-standard"]).stdout.splitlines() if p
    ]

ignored_prefixes = (
    "lib/l10n/gen/",
    "lib/core/generated/",
    "scripts/loop/",
    ".githooks/",
    "build/",
    ".dart_tool/",
)
generated_suffixes = (".g.dart", ".freezed.dart", ".mocks.dart")

suppress_re = re.compile(r"//\s*ignore(?:_for_file)?\s*:")
skip_test_re = re.compile(
    r"(?:\bskip\s*:\s*(?:true|['\"])|\bsolo\s*:\s*true\b|@Skip\s*\()"
)
expect_re = re.compile(r"\bexpect(?:AccessibilityGuidelines|Later|Throws)?\s*\(")

secret_patterns = [
    ("AWS Access Key", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("GitHub Token", re.compile(r"\bgh[pousr]_[A-Za-z0-9_]{36,}\b")),
    ("Google API Key", re.compile(r"\bAIza[0-9A-Za-z\-_]{35}\b")),
    ("Stripe Live Key", re.compile(r"\bsk_live_[0-9A-Za-z]{24,}\b")),
    ("Slack Token", re.compile(r"\bxox[baprs]-[0-9A-Za-z\-]{10,}\b")),
    ("Private Key Block", re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----")),
]

def is_ignored_file(path):
    return any(path.startswith(p) for p in ignored_prefixes) or path.endswith(generated_suffixes)

def is_test_file(path):
    return (
        path.startswith(("test/", "integration_test/"))
        or path.endswith("_test.dart")
    )

def is_secret_exempt(path):
    base = os.path.basename(path)
    return ".example." in base or path.endswith(".md") or is_ignored_file(path)

added_by_file = {}
removed_by_file = {}
current_file = None

for line in diff_out.splitlines():
    if line.startswith("+++ b/"):
        current_file = line[6:]
        added_by_file.setdefault(current_file, [])
        removed_by_file.setdefault(current_file, [])
    elif line.startswith("+++ /dev/null"):
        current_file = None
    elif current_file and line.startswith("+") and not line.startswith("+++"):
        added_by_file[current_file].append(line[1:])
    elif current_file and line.startswith("-") and not line.startswith("---"):
        removed_by_file[current_file].append(line[1:])

for path in untracked:
    if is_ignored_file(path) or not os.path.isfile(path):
        continue
    try:
        if os.path.getsize(path) > 512_000:
            continue
        with open(path, "r", encoding="utf-8", errors="ignore") as f:
            added_by_file.setdefault(path, []).extend(f.read().splitlines())
    except OSError:
        continue

warnings = []
blocks = []
hints = set()

def record(severity, msg, hint_flag=None):
    if severity == "block":
        blocks.append(msg)
        if hint_flag:
            hints.add(hint_flag)
    else:
        warnings.append(msg)

block_on_tests = mode in ("commit", "full")
block_on_secrets = mode in ("commit", "full")

for path, added_lines in sorted(added_by_file.items()):
    if is_ignored_file(path):
        continue

    if path.endswith(".dart"):
        for line in added_lines:
            if suppress_re.search(line):
                if allow_suppress:
                    warnings.append(
                        f"lint suppression allowed via LOOP_ALLOW_SUPPRESS=1 in {path}: {line.strip()[:100]}"
                    )
                else:
                    record("warn", f"lint suppression added in {path}: {line.strip()[:100]}")
            if is_test_file(path) and skip_test_re.search(line):
                if allow_test_removal:
                    warnings.append(
                        f"skipped/solo test marker allowed via LOOP_ALLOW_TEST_REMOVAL=1 in {path}: {line.strip()[:100]}"
                    )
                else:
                    record(
                        "block" if block_on_tests else "warn",
                        f"skipped/solo test marker added in {path}: {line.strip()[:100]}",
                        "LOOP_ALLOW_TEST_REMOVAL=1",
                    )

    if path.endswith("_test.dart") and path in removed_by_file:
        removed_expects = sum(1 for l in removed_by_file[path] if expect_re.search(l))
        added_expects = sum(1 for l in added_lines if expect_re.search(l))
        if removed_expects - added_expects >= 2:
            if allow_test_removal:
                warnings.append(
                    f"net deletion of {removed_expects - added_expects} assertion(s) allowed via LOOP_ALLOW_TEST_REMOVAL=1 in {path}"
                )
            else:
                record(
                    "block" if mode == "commit" else "warn",
                    f"net deletion of {removed_expects - added_expects} assertion(s) in {path}",
                    "LOOP_ALLOW_TEST_REMOVAL=1",
                )

    if not is_secret_exempt(path):
        for line in added_lines:
            for label, pat in secret_patterns:
                if pat.search(line):
                    if allow_secret_fp:
                        warnings.append(
                            f"LOUD WARNING: possible {label} in {path} bypassed via LOOP_ALLOW_SECRET_FP=1 — verify it is a false positive and prefer .gitleaksignore."
                        )
                    else:
                        record(
                            "block" if block_on_secrets else "warn",
                            f"possible {label} added in {path}",
                            "LOOP_ALLOW_SECRET_FP=1 (last resort for verified false positives only)",
                        )

if gitleaks_failed:
    blocks.append("gitleaks reported secret findings in staged changes")
    hints.add("LOOP_ALLOW_SECRET_FP=1 (last resort for verified false positives only)")

for w in warnings:
    print(f"[loop] WARN (anti-gaming): {w}", file=sys.stderr)
for b in blocks:
    print(f"[loop] BLOCK (anti-gaming): {b}", file=sys.stderr)

if blocks:
    hint_str = ", ".join(sorted(hints))
    print(
        f"[loop] Fix the issues above. Narrow override(s): {hint_str}.",
        file=sys.stderr,
    )
    sys.exit(1)
PY
