#!/usr/bin/env bash
# Single agent-agnostic verification entrypoint for flutter-blueprint.
# Modes: fast | commit | full | status
# Env overrides:
#   LOOP_SKIP=1                Bypass verification with notice
#   LOOP_VERBOSE=1             Show full uncompressed tool output
#   LOOP_ALLOW_SUPPRESS=1      Allow newly added lint suppressions only
#   LOOP_ALLOW_TEST_REMOVAL=1  Allow skipped tests / net deleted assertions only
#   LOOP_ALLOW_SECRET_FP=1     Last-resort override for verified false-positive secrets only
#   LOOP_CHECK_DEPS=1          Also run tool/check_deps.sh in full mode
#   LOOP_CHECK_FORMAT=1        Fail full mode on pre-existing unformatted files
#   LOOP_TIMING=1              Print per-step elapsed time
#   LOOP_BASE_SHA              Explicit base commit for diff-based checks (full mode)
#   FLUTTER_CMD / DART_CMD     Override Flutter/Dart executables
set -euo pipefail

MODE="${1:-fast}"
SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
COMPACT="$SCRIPT_DIR/compact.sh"
ANTI_GAMING="$SCRIPT_DIR/anti_gaming.sh"

if [ "${LOOP_SKIP:-0}" = "1" ]; then
  echo "[loop] skipped via LOOP_SKIP=1" >&2
  exit 0
fi

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "[loop] not inside a git repository; skipping." >&2
  exit 0
fi

ROOT_DIR="$(git rev-parse --show-toplevel)"
cd "$ROOT_DIR"

resolve_toolchains() {
  if [ -z "${FLUTTER_CMD:-}" ]; then
    if [ -f "$ROOT_DIR/.fvmrc" ] && command -v fvm >/dev/null 2>&1 && [ -d "$ROOT_DIR/.fvm/flutter_sdk" ]; then
      FLUTTER_CMD="fvm flutter"
    elif command -v flutter >/dev/null 2>&1; then
      FLUTTER_CMD="flutter"
    else
      FLUTTER_CMD=""
    fi
  fi
  if [ -z "${DART_CMD:-}" ]; then
    if [ -f "$ROOT_DIR/.fvmrc" ] && command -v fvm >/dev/null 2>&1 && [ -d "$ROOT_DIR/.fvm/flutter_sdk" ]; then
      DART_CMD="fvm dart"
    elif command -v dart >/dev/null 2>&1; then
      DART_CMD="dart"
    else
      DART_CMD=""
    fi
  fi
}

resolve_toolchains

now_ms() {
  python3 -c 'import time; print(int(time.time()*1000))'
}

run_compact() {
  local label="$1"
  shift
  if [ "${LOOP_TIMING:-0}" = "1" ]; then
    local t0 t1
    t0="$(now_ms)"
    bash "$COMPACT" "$label" -- "$@"
    t1="$(now_ms)"
    printf '[loop] time %s: %.2fs\n' "$label" "$(python3 -c "print(($t1-$t0)/1000.0)")" >&2
  else
    bash "$COMPACT" "$label" -- "$@"
  fi
}

if [ "$MODE" = "status" ]; then
  echo "=== Loop Engineering Status ==="
  echo "  repo:        $ROOT_DIR"
  echo "  flutter:     ${FLUTTER_CMD:-<missing>}"
  echo "  dart:        ${DART_CMD:-<missing>}"
  echo "  shellcheck:  $(command -v shellcheck || echo '<not installed>')"
  echo "  gitleaks:    $(command -v gitleaks || echo '<not installed; using built-in regex scan>')"
  echo "  hooksPath:   $(git config --get core.hooksPath || echo '<default .git/hooks>')"
  echo "  antigravity: $([ -f "$ROOT_DIR/.agents/hooks.json" ] && echo 'configured' || echo 'missing')"
  echo "  claude code: $([ -f "$ROOT_DIR/.claude/settings.json" ] && echo 'configured' || echo 'missing')"
  echo "  ci workflow: $([ -f "$ROOT_DIR/.github/workflows/ci.yml" ] && echo 'present' || echo 'missing')"
  echo "  env flags:   LOOP_SKIP=${LOOP_SKIP:-0} LOOP_VERBOSE=${LOOP_VERBOSE:-0} LOOP_ALLOW_SUPPRESS=${LOOP_ALLOW_SUPPRESS:-0} LOOP_ALLOW_TEST_REMOVAL=${LOOP_ALLOW_TEST_REMOVAL:-0} LOOP_ALLOW_SECRET_FP=${LOOP_ALLOW_SECRET_FP:-0} LOOP_CHECK_DEPS=${LOOP_CHECK_DEPS:-0} LOOP_CHECK_FORMAT=${LOOP_CHECK_FORMAT:-0} LOOP_TIMING=${LOOP_TIMING:-0} LOOP_BASE_SHA=${LOOP_BASE_SHA:-${GITHUB_BASE_SHA:-<auto>}}"
  exit 0
fi

has_head() {
  git rev-parse --verify HEAD >/dev/null 2>&1
}

collect_changed_files() {
  local source_mode="$1" # working | staged
  if [ "$source_mode" = "staged" ]; then
    git diff --cached --name-only --diff-filter=ACMR 2>/dev/null | sort -u
  elif has_head; then
    {
      git diff --name-only --diff-filter=ACMR HEAD 2>/dev/null || true
      git ls-files --others --exclude-standard 2>/dev/null || true
    } | sort -u
  else
    {
      git diff --cached --name-only --diff-filter=ACMR 2>/dev/null || true
      git ls-files --others --exclude-standard 2>/dev/null || true
    } | sort -u
  fi
}

require_toolchains() {
  if [ -z "$FLUTTER_CMD" ] || [ -z "$DART_CMD" ]; then
    echo "[loop] flutter/dart not found in PATH (or .fvm/flutter_sdk missing)." >&2
    if [ "$MODE" = "fast" ]; then
      exit 0
    fi
    exit 127
  fi
}

# Smart auto-format:
# - New (untracked) or already-clean-at-HEAD files: auto-format in place in fast mode
#   (in commit mode, warn without mutating the index or partially staged files).
# - Existing files with legacy format drift at HEAD: skip auto-format and warn so
#   small PR diffs stay clean.
smart_format_files() {
  local scope_mode="$1" # fast | commit
  shift
  local files=("$@")
  [ "${#files[@]}" -eq 0 ] && return 0

  python3 - "$scope_mode" "$DART_CMD" "${files[@]}" <<'PY'
import os
import subprocess
import sys

scope_mode = sys.argv[1]
dart_cmd = sys.argv[2].split()
files = sys.argv[3:]

def run(cmd, input_data=None):
    return subprocess.run(
        cmd,
        input=input_data,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
    )

has_head = run(["git", "rev-parse", "--verify", "HEAD"]).returncode == 0
auto_formatted = []
needs_format_warn = []
legacy_skipped = []

for path in files:
    if not os.path.isfile(path):
        continue
    # Check whether the file currently needs formatting.
    chk = run(dart_cmd + ["format", "--output=none", "--set-exit-if-changed", path])
    if chk.returncode == 0:
        continue

    is_legacy_dirty = False
    if has_head:
        in_head = run(["git", "cat-file", "-e", f"HEAD:{path}"]).returncode == 0
        if in_head:
            head_content = run(["git", "show", f"HEAD:{path}"])
            if head_content.returncode == 0:
                head_fmt = run(
                    dart_cmd + ["format", "--output=show"],
                    input_data=head_content.stdout,
                )
                # Strip the trailing "Formatted ..." summary line only if present.
                formatted_lines = head_fmt.stdout.splitlines()
                if formatted_lines and formatted_lines[-1].startswith("Formatted "):
                    head_formatted = "\n".join(formatted_lines[:-1]) + ("\n" if head_content.stdout.endswith("\n") else "")
                else:
                    head_formatted = head_fmt.stdout
                if head_fmt.returncode == 0 and head_formatted != head_content.stdout:
                    is_legacy_dirty = True

    if is_legacy_dirty:
        legacy_skipped.append(path)
        continue

    if scope_mode == "commit":
        # Avoid silently mutating staged/partially staged files during pre-commit.
        needs_format_warn.append(path)
    else:
        fmt = run(dart_cmd + ["format", path])
        if fmt.returncode == 0:
            auto_formatted.append(path)

if auto_formatted:
    print(f"[loop] AUTO-FORMATTED: {', '.join(auto_formatted)}")
if legacy_skipped:
    print(
        f"[loop] WARN: legacy format drift in {', '.join(legacy_skipped)} "
        f"(skipped to keep diff clean; run a standalone reformat PR).",
        file=sys.stderr,
    )
if needs_format_warn:
    print(
        f"[loop] WARN: unformatted clean/new file(s): {', '.join(needs_format_warn)} "
        f"— run '{' '.join(dart_cmd)} format {' '.join(needs_format_warn)}' and re-stage.",
        file=sys.stderr,
    )
    sys.exit(1)
PY
}

# Deterministic fresh-context review reminder (Standard tier: non-blocking).
emit_review_reminder() {
  local use_staged="$1" # 0 | 1
  python3 - "$use_staged" <<'PY'
import os
import subprocess
import sys

use_staged = sys.argv[1] == "1"

def run(cmd):
    return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)

has_head = run(["git", "rev-parse", "--verify", "HEAD"]).returncode == 0
if use_staged:
    numstat = run(["git", "diff", "--cached", "--numstat", "--diff-filter=ACMR"]).stdout
    untracked = []
elif has_head:
    numstat = run(["git", "diff", "HEAD", "--numstat", "--diff-filter=ACMR"]).stdout
    untracked = [
        p for p in run(["git", "ls-files", "--others", "--exclude-standard"]).stdout.splitlines() if p
    ]
else:
    numstat = run(["git", "diff", "--cached", "--numstat", "--diff-filter=ACMR"]).stdout
    untracked = [
        p for p in run(["git", "ls-files", "--others", "--exclude-standard"]).stdout.splitlines() if p
    ]

ignored_prefixes = (
    "lib/l10n/gen/",
    "lib/core/generated/",
    "docs/",
    "ADR/",
    "website/",
    "build/",
    ".dart_tool/",
)
sensitive_prefixes = (
    "lib/core/network/",
    "lib/core/storage/",
    "lib/di/",
    "lib/navigation/",
    "packages/app_lints/",
)
logic_suffixes = (".dart", ".sh", ".py", ".yaml", ".yml", ".arb")

def is_logic_file(path):
    if any(path.startswith(p) for p in ignored_prefixes):
        return False
    if path.endswith((".md", ".txt", ".g.dart", ".freezed.dart", ".mocks.dart")):
        return False
    return path.endswith(logic_suffixes) or path.startswith(".githooks/")

logic_files = set()
total_lines = 0

for line in numstat.splitlines():
    parts = line.split("\t")
    if len(parts) < 3:
        continue
    added, deleted, path = parts[0], parts[1], parts[2]
    if not is_logic_file(path):
        continue
    logic_files.add(path)
    if added.isdigit():
        total_lines += int(added)
    if deleted.isdigit():
        total_lines += int(deleted)

for path in untracked:
    if not is_logic_file(path) or not os.path.isfile(path):
        continue
    logic_files.add(path)
    try:
        with open(path, "r", encoding="utf-8", errors="ignore") as f:
            total_lines += sum(1 for _ in f)
    except OSError:
        pass

sensitive_hits = sorted(f for f in logic_files if any(f.startswith(p) for p in sensitive_prefixes))
reasons = []
if total_lines >= 80:
    reasons.append(f"{total_lines} logic lines changed (>= 80)")
if len(logic_files) >= 3:
    reasons.append(f"{len(logic_files)} logic files changed (>= 3)")
if sensitive_hits:
    reasons.append(f"sensitive path(s): {', '.join(sensitive_hits[:3])}")

if reasons:
    print(
        f"[loop] review recommended: {'; '.join(reasons)} — "
        f"run fresh-context review using scripts/loop/review-prompt.md",
        file=sys.stderr,
    )
PY
}

validate_shell_scripts() {
  local scripts=()
  while IFS= read -r f; do
    [ -n "$f" ] && [ -f "$f" ] && scripts+=("$f")
  done < <(find scripts/loop .githooks -type f \( -name '*.sh' -o -path '.githooks/*' \) 2>/dev/null | sort || true)
  if [ "${#scripts[@]}" -gt 0 ]; then
    local s
    for s in "${scripts[@]}"; do
      run_compact "bash -n $s" bash -n "$s"
      if command -v shellcheck >/dev/null 2>&1; then
        run_compact "shellcheck $s" shellcheck "$s"
      fi
    done
  fi
}

validate_json_configs() {
  local configs=()
  local cfg
  for cfg in ".agents/hooks.json" ".claude/settings.json"; do
    [ -f "$cfg" ] && configs+=("$cfg")
  done
  if [ "${#configs[@]}" -gt 0 ]; then
    run_compact "json config check" python3 -c '
import json, sys
for p in sys.argv[1:]:
    with open(p, "r", encoding="utf-8") as f:
        json.load(f)
' "${configs[@]}"
  fi
}

run_scoped() {
  local scope_mode="$1" # fast | commit
  local use_staged=0
  local changed=""

  if [ "$scope_mode" = "commit" ]; then
    changed="$(collect_changed_files staged)"
    if [ -n "$changed" ]; then
      use_staged=1
    elif [ "${LOOP_FROM_GIT_HOOK:-0}" = "1" ]; then
      exit 0
    else
      changed="$(collect_changed_files working)"
    fi
  else
    changed="$(collect_changed_files working)"
  fi

  if [ -z "$changed" ]; then
    exit 0
  fi

  local dart_files=()
  local root_analyze_files=()
  local test_files=()
  local shell_files=()
  local config_changed=0
  local l10n_changed=0
  local app_lints_changed=0
  local relevant=0
  local f rel candidate

  while IFS= read -r f; do
    [ -z "$f" ] && continue
    [ ! -f "$f" ] && continue

    case "$f" in
      lib/l10n/gen/*|lib/core/generated/*|build/*|.dart_tool/*)
        continue
        ;;
      scripts/loop/*.sh|scripts/loop/adapters/*.sh|.githooks/*)
        shell_files+=("$f")
        relevant=1
        ;;
      l10n.yaml|lib/l10n/*.arb)
        l10n_changed=1
        relevant=1
        ;;
      pubspec.yaml|pubspec.lock|analysis_options.yaml)
        config_changed=1
        relevant=1
        ;;
      packages/app_lints/*)
        app_lints_changed=1
        relevant=1
        if [[ "$f" == *.dart ]]; then
          dart_files+=("$f")
        fi
        ;;
      *.dart)
        relevant=1
        dart_files+=("$f")
        root_analyze_files+=("$f")
        if [[ "$f" == test/*_test.dart ]]; then
          test_files+=("$f")
        elif [[ "$f" == lib/*.dart ]]; then
          rel="${f#lib/}"
          candidate="test/${rel%.dart}_test.dart"
          if [ -f "$candidate" ]; then
            test_files+=("$candidate")
          fi
        fi
        ;;
    esac
  done <<< "$changed"

  if [ "$relevant" -eq 0 ]; then
    exit 0
  fi

  local uniq_tests=()
  if [ "${#test_files[@]}" -gt 0 ]; then
    while IFS= read -r f; do
      [ -n "$f" ] && uniq_tests+=("$f")
    done < <(printf '%s\n' "${test_files[@]}" | sort -u)
  fi

  if [ "${#shell_files[@]}" -gt 0 ]; then
    local s
    for s in "${shell_files[@]}"; do
      run_compact "bash -n $s" bash -n "$s"
    done
  fi

  # Read-only codegen notice: never mutate generated files silently on Stop/fast/commit.
  if [ "$l10n_changed" -eq 1 ]; then
    echo "[loop] NOTICE: l10n inputs changed (read-only check) — run '${FLUTTER_CMD:-fvm flutter} gen-l10n' if generated files need updating." >&2
  fi

  local need_flutter=0
  if [ "${#dart_files[@]}" -gt 0 ] || [ "$config_changed" -eq 1 ] || [ "$app_lints_changed" -eq 1 ]; then
    need_flutter=1
  fi

  if [ "$need_flutter" -eq 1 ]; then
    require_toolchains
    # shellcheck disable=SC2206
    local flutter_arr=($FLUTTER_CMD)

    if [ "${#dart_files[@]}" -gt 0 ]; then
      if [ "${LOOP_TIMING:-0}" = "1" ]; then
        local t0 t1
        t0="$(now_ms)"
        smart_format_files "$scope_mode" "${dart_files[@]}"
        t1="$(now_ms)"
        printf '[loop] time smart-format: %.2fs\n' "$(python3 -c "print(($t1-$t0)/1000.0)")" >&2
      else
        smart_format_files "$scope_mode" "${dart_files[@]}"
      fi
    fi

    if [ "$app_lints_changed" -eq 1 ]; then
      run_compact "app_lints analyze" bash -c "cd '$ROOT_DIR/packages/app_lints' && $DART_CMD analyze"
      run_compact "app_lints test" bash -c "cd '$ROOT_DIR/packages/app_lints' && $DART_CMD test"
    fi

    if [ "$config_changed" -eq 1 ]; then
      run_compact "flutter analyze (all)" "${flutter_arr[@]}" analyze --no-pub
    elif [ "${#root_analyze_files[@]}" -gt 0 ]; then
      run_compact "flutter analyze (changed)" "${flutter_arr[@]}" analyze --no-pub "${root_analyze_files[@]}"
    fi

    if [ "${#uniq_tests[@]}" -gt 0 ]; then
      run_compact "affected flutter tests (${#uniq_tests[@]})" "${flutter_arr[@]}" test --no-pub "${uniq_tests[@]}"
    fi
  fi

  if [ "$scope_mode" = "commit" ]; then
    if [ "$use_staged" -eq 1 ]; then
      bash "$ANTI_GAMING" --mode=commit --staged
    else
      bash "$ANTI_GAMING" --mode=commit
    fi
  else
    bash "$ANTI_GAMING" --mode=warn
  fi

  emit_review_reminder "$use_staged"
}

run_full() {
  require_toolchains
  # shellcheck disable=SC2206
  local flutter_arr=($FLUTTER_CMD)
  # shellcheck disable=SC2206
  local dart_arr=($DART_CMD)

  validate_shell_scripts
  validate_json_configs

  run_compact "app_lints analyze" bash -c "cd '$ROOT_DIR/packages/app_lints' && $DART_CMD analyze"
  run_compact "app_lints test" bash -c "cd '$ROOT_DIR/packages/app_lints' && $DART_CMD test"

  # Read-only check: CI runs flutter gen-l10n explicitly before verify.sh full.
  if [ ! -d "$ROOT_DIR/lib/l10n/gen" ]; then
    echo "[loop] FAIL: lib/l10n/gen is missing. Run '${FLUTTER_CMD} gen-l10n' first." >&2
    exit 1
  fi

  if [ "${LOOP_CHECK_FORMAT:-0}" = "1" ]; then
    run_compact "dart format check" "${dart_arr[@]}" format --output=none --set-exit-if-changed lib test packages/app_lints
  else
    local fmt_out fmt_summary
    fmt_out="$("${dart_arr[@]}" format --output=none --set-exit-if-changed lib test packages/app_lints 2>&1 || true)"
    fmt_summary="$(printf '%s\n' "$fmt_out" | tail -n 1)"
    if printf '%s\n' "$fmt_out" | grep -q '^Changed '; then
      echo "[loop] WARN: dart format drift detected ($fmt_summary). Set LOOP_CHECK_FORMAT=1 to enforce globally (consider standalone reformat PR + .git-blame-ignore-revs)." >&2
    else
      echo "[loop] OK: dart format check"
    fi
  fi

  run_compact "flutter analyze" "${flutter_arr[@]}" analyze --no-pub
  run_compact "flutter test" "${flutter_arr[@]}" test --no-pub

  bash "$ANTI_GAMING" --mode=full

  if [ "${LOOP_CHECK_DEPS:-0}" = "1" ] && [ -f "$ROOT_DIR/tool/check_deps.sh" ]; then
    run_compact "check_deps.sh" env FLUTTER_CMD="$FLUTTER_CMD" DART_CMD="$DART_CMD" sh "$ROOT_DIR/tool/check_deps.sh"
  fi
}

case "$MODE" in
  fast) run_scoped fast ;;
  commit) run_scoped commit ;;
  full) run_full ;;
  *)
    echo "Usage: verify.sh [fast|commit|full|status]" >&2
    exit 2
    ;;
esac
