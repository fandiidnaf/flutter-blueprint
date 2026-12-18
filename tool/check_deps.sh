#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_DIR="$(dirname -- "$SCRIPT_DIR")"
FLUTTER_CMD="${FLUTTER_CMD:-fvm flutter}"
DART_CMD="${DART_CMD:-fvm dart}"

check_package() {
  PKG_LABEL="$1"
  PKG_DIR="$2"
  PUB_CMD="$3"
  ALLOW_APPROVED_OVERRIDES="${4:-false}"

  echo "Checking dependencies for $PKG_LABEL..."

  OUTDATED_JSON="$(cd "$PKG_DIR" && $PUB_CMD pub outdated --show-all --json)"

  OUTDATED_JSON="$OUTDATED_JSON" python3 - "$PKG_LABEL" "$ROOT_DIR" "$PKG_DIR/pubspec.yaml" "$PKG_DIR/pubspec.lock" "$ALLOW_APPROVED_OVERRIDES" <<'PY'
import json
import os
import re
import sys
import urllib.error
import urllib.request

label, root_dir, pubspec_path, lock_path, allow_overrides_flag = (
    sys.argv[1],
    sys.argv[2],
    sys.argv[3],
    sys.argv[4],
    sys.argv[5] == "true",
)
data = json.loads(os.environ["OUTDATED_JSON"])

# ADR-0005 approved temporary vendored forks (none by default in clean blueprint).
APPROVED_OVERRIDES = {}

errors = []

# 1. Inspect pub outdated --show-all --json report
for pkg in data.get("packages", []):
    name = pkg["package"]
    kind = pkg.get("kind", "")
    cur_info = pkg.get("current") or {}
    res_info = pkg.get("resolvable") or {}
    lat_info = pkg.get("latest") or {}
    cur = cur_info.get("version")
    res = res_info.get("version")
    lat = lat_info.get("version")
    is_overridden = bool(cur_info.get("overridden"))

    if is_overridden and name in APPROVED_OVERRIDES:
        continue

    if pkg.get("isCurrentRetracted"):
        errors.append(f"[{label}] {name} ({cur}) is RETRACTED on pub.dev.")
    if pkg.get("isCurrentAffectedByAdvisory"):
        errors.append(f"[{label}] {name} ({cur}) has an active security advisory on pub.dev.")
    if kind in ("direct", "dev"):
        if pkg.get("isDiscontinued"):
            replaced = pkg.get("replacedBy")
            hint = f" (replaced by {replaced})" if replaced else ""
            errors.append(f"[{label}] Direct/dev package {name} is DISCONTINUED{hint}.")
        if cur and lat and cur != lat:
            errors.append(
                f"[{label}] Direct/dev package {name} is outdated: current={cur}, latest={lat}. "
                f"Use the latest pub.dev version."
            )
    if cur and res and cur != res:
        errors.append(
            f"[{label}] Package {name} has resolvable upgrade waiting in lockfile: current={cur}, resolvable={res}. "
            f"Run pub upgrade."
        )

# 2. Inspect pubspec.yaml constraints, overrides, and pubspec.lock
declared = {}
overrides = {}
in_section = None
current_override_pkg = None
override_start_line = None

with open(pubspec_path, "r", encoding="utf-8") as f:
    for lineno, raw in enumerate(f, 1):
        line = raw.split("#", 1)[0].rstrip()
        if not line.strip():
            continue
        if re.match(r"^(dependencies|dev_dependencies):\s*$", line):
            in_section = line.strip().rstrip(":")
            current_override_pkg = None
            continue
        if re.match(r"^dependency_overrides:\s*$", line):
            in_section = "dependency_overrides"
            override_start_line = lineno
            current_override_pkg = None
            continue
        if re.match(r"^[a-zA-Z0-9_]+:", line):
            in_section = None
            current_override_pkg = None
            continue
        if in_section in ("dependencies", "dev_dependencies"):
            m_any = re.match(r"^\s{2}([a-z0-9_]+):\s*any\b", line)
            if m_any:
                errors.append(f"[{label}] pubspec.yaml:{lineno}: {m_any.group(1)} uses 'any' constraint (forbidden).")
            m_caret = re.match(r"^\s{2}([a-z0-9_]+):\s*\^([0-9]+\.[0-9]+\.[0-9]+[^\s]*)", line)
            if m_caret:
                pkg_name, lower_bound = m_caret.group(1), m_caret.group(2)
                declared[pkg_name] = (lineno, lower_bound)
                if pkg_name in ("google_maps_flutter_ios_sdk9", "google_maps_flutter_ios_sdk10"):
                    errors.append(
                        f"[{label}] pubspec.yaml:{lineno}: {pkg_name} targets legacy iOS Maps SDK; "
                        f"use google_maps_flutter_ios_sdk11."
                    )
        elif in_section == "dependency_overrides":
            m_ov = re.match(r"^\s{2}([a-z0-9_]+):\s*(.*)$", line)
            if m_ov:
                current_override_pkg = m_ov.group(1)
                inline = m_ov.group(2).strip()
                overrides[current_override_pkg] = (lineno, inline or None)
                continue
            m_path = re.match(r"^\s{4}path:\s*(.+)$", line)
            if m_path and current_override_pkg:
                old_line, _ = overrides[current_override_pkg]
                overrides[current_override_pkg] = (old_line, f"path:{m_path.group(1).strip()}")
                current_override_pkg = None

if overrides:
    if not allow_overrides_flag:
        errors.append(f"[{label}] pubspec.yaml:{override_start_line}: dependency_overrides is forbidden.")
    else:
        for pkg_name, (lineno, target) in sorted(overrides.items()):
            spec = APPROVED_OVERRIDES.get(pkg_name)
            if not spec:
                errors.append(
                    f"[{label}] pubspec.yaml:{lineno}: unapproved dependency_overrides '{pkg_name}'. "
                    f"Record an ADR before overriding."
                )
                continue
            expected_target = f"path:{spec['path']}"
            if target != expected_target:
                errors.append(
                    f"[{label}] pubspec.yaml:{lineno}: override '{pkg_name}' must point to {expected_target} "
                    f"(got {target})."
                )
                continue
            fork_dir = os.path.join(root_dir, spec["path"])
            if not os.path.isdir(fork_dir):
                errors.append(f"[{label}] Vendored fork directory missing: {spec['path']}")

            try:
                req = urllib.request.Request(
                    f"https://pub.dev/api/packages/{pkg_name}",
                    headers={"Accept": "application/vnd.pub.v2+json", "User-Agent": "blueprint-check-deps/1.0"},
                )
                with urllib.request.urlopen(req, timeout=5) as resp:
                    meta = json.loads(resp.read().decode("utf-8"))
                upstream_latest = (meta.get("latest") or {}).get("version")
                if upstream_latest and upstream_latest != spec["baseline"]:
                    errors.append(
                        f"[{label}] Upstream pub.dev now has {pkg_name} {upstream_latest} "
                        f"(vendored baseline: {spec['baseline']}). Inspect changelog/build.gradle "
                        f"and remove {spec['path']} + dependency_overrides if resolved ({spec['adr']})."
                    )
            except (urllib.error.URLError, TimeoutError, ValueError) as exc:
                print(f"INFO: [{label}] Skipped online pub.dev check for {pkg_name} ({exc}).")

        preview_pubspec = os.path.join(root_dir, ".widget_preview", "pubspec.yaml")
        if os.path.isfile(preview_pubspec):
            preview_text = open(preview_pubspec, "r", encoding="utf-8").read()
            for pkg_name, (_, target) in sorted(overrides.items()):
                if f"  {pkg_name}:" not in preview_text:
                    errors.append(
                        f"[{label}] .widget_preview/pubspec.yaml is missing override for '{pkg_name}'. "
                        f"Run 'sh tool/sync_widget_preview_overrides.sh'."
                    )

locked = {}
current_pkg = None
with open(lock_path, "r", encoding="utf-8") as f:
    for line in f:
        m_pkg = re.match(r"^  ([a-z0-9_]+):\s*$", line)
        if m_pkg:
            current_pkg = m_pkg.group(1)
            continue
        m_ver = re.match(r'^\s+version:\s+"([^"]+)"', line)
        if m_ver and current_pkg:
            locked[current_pkg] = m_ver.group(1)
            current_pkg = None

for pkg_name, (lineno, lower_bound) in sorted(declared.items()):
    locked_ver = locked.get(pkg_name)
    if locked_ver and lower_bound != locked_ver:
        errors.append(
            f"[{label}] pubspec.yaml:{lineno}: {pkg_name} declares ^{lower_bound}, "
            f"but lockfile resolved ^{locked_ver}. Sync pubspec.yaml to ^{locked_ver}."
        )

if errors:
    for err in errors:
        print(f"ERROR: {err}", file=sys.stderr)
    sys.exit(1)

print(f"OK: {label} dependencies are latest and synchronized.")
PY
}

check_package "flutter_blueprint (root)" "$ROOT_DIR" "$FLUTTER_CMD" "true"
check_package "app_lints" "$ROOT_DIR/packages/app_lints" "$DART_CMD" "false"
