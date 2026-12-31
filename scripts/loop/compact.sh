#!/usr/bin/env bash
# Runs a command with captured output.
# - Exit 0: discards noisy output and prints a single concise pass line
#   (unless LOOP_QUIET_PASS=1).
# - Non-zero: strips ANSI/boilerplate, caps to actionable lines (~80 / ~4 KB),
#   and appends the full temp log path.
# - LOOP_VERBOSE=1 bypasses compaction entirely.
set -euo pipefail

if [ $# -lt 3 ]; then
  echo "Usage: compact.sh <label> -- <cmd> [args...]" >&2
  exit 2
fi

LABEL="$1"
shift
if [ "$1" != "--" ]; then
  echo "Usage: compact.sh <label> -- <cmd> [args...]" >&2
  exit 2
fi
shift

LOG_FILE="$(mktemp "${TMPDIR:-/tmp}/loop-compact.XXXXXX")"

set +e
"$@" >"$LOG_FILE" 2>&1
STATUS=$?
set -e

if [ "$STATUS" -eq 0 ]; then
  rm -f "$LOG_FILE"
  if [ "${LOOP_QUIET_PASS:-0}" != "1" ]; then
    echo "[loop] OK: $LABEL"
  fi
  exit 0
fi

echo "[loop] FAIL ($STATUS): $LABEL" >&2
if [ "${LOOP_VERBOSE:-0}" = "1" ]; then
  cat "$LOG_FILE" >&2
  echo "[loop] Full log: $LOG_FILE" >&2
  exit "$STATUS"
fi

python3 - "$LOG_FILE" <<'PY' >&2
import re
import sys

path = sys.argv[1]
max_lines = 80
max_bytes = 4096

ansi_re = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")
# Filter noisy passing progress lines emitted by dart/flutter test & pub.
noise_re = re.compile(
    r"^\s*$|^\d{2}:\d{2}\s+\+\d+:\s+(?!.*\[E\])|^\s*Downloading |^\s*Resolving dependencies"
)
interesting_re = re.compile(
    r"(error|warning|info|fail|exception|assert|expected|actual|\[E\]|•|"
    r"^\s*\w+\.dart:\d+:\d+|line \d+|Formatted \d+ file|Changed |Some tests failed|"
    r"issues? found|Test failed)",
    re.IGNORECASE,
)

with open(path, "r", encoding="utf-8", errors="replace") as f:
    raw_lines = [ansi_re.sub("", line.rstrip("\r\n")) for line in f]

# Prefer actionable lines if output is large; keep context around errors.
cleaned = [line for line in raw_lines if line.strip()]
if len(cleaned) > max_lines:
    selected_idx = set()
    for i, line in enumerate(cleaned):
        if interesting_re.search(line) and not noise_re.search(line):
            for j in range(max(0, i - 1), min(len(cleaned), i + 3)):
                selected_idx.add(j)
    # Always preserve the last 10 summary lines.
    for j in range(max(0, len(cleaned) - 10), len(cleaned)):
        selected_idx.add(j)
    if selected_idx:
        lines = [cleaned[i] for i in sorted(selected_idx)]
    else:
        lines = cleaned[-max_lines:]
else:
    lines = cleaned

if len(lines) > max_lines:
    head = lines[: max_lines - 20]
    tail = lines[-20:]
    lines = head + [f"... ({len(lines) - max_lines} lines omitted) ..."] + tail

output_lines = []
total_bytes = 0
for line in lines:
    encoded_len = len(line.encode("utf-8")) + 1
    if total_bytes + encoded_len > max_bytes and output_lines:
        output_lines.append("... (output capped at 4 KB) ...")
        break
    output_lines.append(line)
    total_bytes += encoded_len

for line in output_lines:
    print(line)
PY

echo "[loop] Full log: $LOG_FILE" >&2
exit "$STATUS"
