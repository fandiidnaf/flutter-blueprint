#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_DIR="$(dirname -- "$SCRIPT_DIR")"
PREVIEW_DIR="$ROOT_DIR/.widget_preview"
PREVIEW_PUBSPEC="$PREVIEW_DIR/pubspec.yaml"

if [ ! -f "$PREVIEW_PUBSPEC" ]; then
  echo "Skipped .widget_preview override sync (.widget_preview/pubspec.yaml not generated yet)."
  exit 0
fi

python3 - "$ROOT_DIR" "$ROOT_DIR/pubspec.yaml" "$PREVIEW_PUBSPEC" <<'PY'
import os
import re
import sys

root_dir, root_pubspec, preview_pubspec = sys.argv[1], sys.argv[2], sys.argv[3]

overrides = {}
in_overrides = False
current_pkg = None

with open(root_pubspec, "r", encoding="utf-8") as f:
    for raw in f:
        line = raw.split("#", 1)[0].rstrip()
        if not line.strip():
            continue
        if re.match(r"^dependency_overrides:\s*$", line):
            in_overrides = True
            current_pkg = None
            continue
        if in_overrides and re.match(r"^[a-zA-Z0-9_]+:", line):
            in_overrides = False
            current_pkg = None
            continue
        if in_overrides:
            m_pkg = re.match(r"^\s{2}([a-z0-9_]+):\s*(.*)$", line)
            if m_pkg:
                current_pkg = m_pkg.group(1)
                inline_val = m_pkg.group(2).strip()
                if inline_val:
                    overrides[current_pkg] = ("raw", inline_val)
                    current_pkg = None
                continue
            m_path = re.match(r"^\s{4}path:\s*(.+)$", line)
            if m_path and current_pkg:
                rel_or_abs = m_path.group(1).strip().strip("'\"")
                abs_path = (
                    rel_or_abs
                    if os.path.isabs(rel_or_abs)
                    else os.path.abspath(os.path.join(root_dir, rel_or_abs))
                )
                overrides[current_pkg] = ("path", abs_path)
                current_pkg = None

with open(preview_pubspec, "r", encoding="utf-8") as f:
    preview_lines = f.read().splitlines()

out_lines = []
i = 0
found_section = False
while i < len(preview_lines):
    line = preview_lines[i]
    if re.match(r"^dependency_overrides:\s*$", line):
        found_section = True
        out_lines.append("dependency_overrides:")
        i += 1
        while i < len(preview_lines) and (
            not preview_lines[i].strip() or preview_lines[i].startswith(" ")
        ):
            i += 1
        out_lines.append("  flutter_blueprint:")
        out_lines.append(f"    path: {root_dir}")
        for pkg, (kind, val) in sorted(overrides.items()):
            if kind == "path":
                out_lines.append(f"  {pkg}:")
                out_lines.append(f"    path: {val}")
            else:
                out_lines.append(f"  {pkg}: {val}")
        continue
    out_lines.append(line)
    i += 1

if not found_section and overrides:
    out_lines.append("dependency_overrides:")
    out_lines.append("  flutter_blueprint:")
    out_lines.append(f"    path: {root_dir}")
    for pkg, (kind, val) in sorted(overrides.items()):
        if kind == "path":
            out_lines.append(f"  {pkg}:")
            out_lines.append(f"    path: {val}")
        else:
            out_lines.append(f"  {pkg}: {val}")

with open(preview_pubspec, "w", encoding="utf-8") as f:
    f.write("\n".join(out_lines) + "\n")
PY
