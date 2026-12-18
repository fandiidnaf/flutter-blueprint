#!/bin/sh
set -eu

if [ "$#" -lt 1 ]; then
  echo "Usage: ./tool/run.sh <dev|staging|prod> [extra flutter run args...]"
  exit 1
fi

ENV="$1"
shift

case "$ENV" in
  dev|staging|prod)
    ;;
  *)
    echo "Error: invalid environment '$ENV'. Expected one of: dev, staging, prod."
    exit 1
    ;;
esac

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_DIR="$(dirname -- "$SCRIPT_DIR")"

sh "$SCRIPT_DIR/setup_env.sh"
cd "$ROOT_DIR"

# ---------- helpers ----------

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  BOLD="$(printf '\033[1m')"
  DIM="$(printf '\033[2m')"
  CYAN="$(printf '\033[36m')"
  GREEN="$(printf '\033[32m')"
  YELLOW="$(printf '\033[33m')"
  RESET="$(printf '\033[0m')"
else
  BOLD=""; DIM=""; CYAN=""; GREEN=""; YELLOW=""; RESET=""
fi

TAB="$(printf '\t')"
ORIGIN_FLAG="--disable-service-origin-check"

has_device_arg() {
  for a in "$@"; do
    case "$a" in
      -d|-d?*|--device-id|--device-id=*) return 0 ;;
    esac
  done
  return 1
}

has_origin_arg() {
  for a in "$@"; do
    [ "$a" = "$ORIGIN_FLAG" ] && return 0
  done
  return 1
}

# Output: "<name>\t<id>" per line
list_devices() {
  fvm flutter devices 2>/dev/null | awk -F' • ' '
    NF >= 3 {
      name = $1; id = $2
      gsub(/^[ \t]+|[ \t]+$/, "", name)
      gsub(/^[ \t]+|[ \t]+$/, "", id)
      print name "\t" id
    }'
}

# ---------- interactive part ----------

DEVICE_ID=""
DEVICE_NAME=""
ADD_ORIGIN=0

if [ -t 0 ] && [ -t 1 ]; then

  # 1) Select a device (skipped if -d/--device-id was already passed)
  if ! has_device_arg "$@"; then
    printf '%sLooking for devices...%s\n' "$DIM" "$RESET"
    DEVICES="$(list_devices)"

    if [ -z "$DEVICES" ]; then
      echo "No devices detected. Try running: fvm flutter doctor"
      exit 1
    fi

    COUNT="$(printf '%s\n' "$DEVICES" | wc -l | tr -d ' ')"

    if [ "$COUNT" -eq 1 ]; then
      CHOSEN="$DEVICES"
      DEVICE_NAME="${CHOSEN%%"$TAB"*}"
      DEVICE_ID="${CHOSEN#*"$TAB"}"
      printf 'Only one device found: %s%s%s\n' "$BOLD" "$DEVICE_NAME" "$RESET"
    else
      printf '\n%sSelect a device for %s%s%s:\n\n' "$BOLD" "$CYAN" "$ENV" "$RESET"
      i=0
      while IFS="$TAB" read -r name id; do
        i=$((i + 1))
        printf '  %s%d)%s %-36s %s%s%s\n' "$CYAN" "$i" "$RESET" "$name" "$DIM" "$id" "$RESET"
      done <<EOF
$DEVICES
EOF
      echo

      while :; do
        printf 'Number [1-%s] (Enter = 1, q = quit): ' "$COUNT"
        read -r choice || exit 1
        if [ -z "$choice" ]; then choice=1; fi
        case "$choice" in
          q|Q) echo "Cancelled."; exit 0 ;;
          *[!0-9]*) echo "  Invalid input." ;;
          *)
            if [ "$choice" -ge 1 ] && [ "$choice" -le "$COUNT" ]; then
              break
            fi
            echo "  Out of range." ;;
        esac
      done

      CHOSEN="$(printf '%s\n' "$DEVICES" | sed -n "${choice}p")"
      DEVICE_NAME="${CHOSEN%%"$TAB"*}"
      DEVICE_ID="${CHOSEN#*"$TAB"}"
    fi
  fi

  # 2) Ask about the origin check flag (skipped if already passed)
  if ! has_origin_arg "$@"; then
    printf '\nInclude %s%s%s? [y/N]: ' "$YELLOW" "$ORIGIN_FLAG" "$RESET"
    read -r answer || answer=""
    case "$answer" in
      y|Y|yes|YES|Yes) ADD_ORIGIN=1 ;;
    esac
  fi
fi

# ---------- build arguments ----------

if [ "$ADD_ORIGIN" -eq 1 ]; then
  set -- "$ORIGIN_FLAG" "$@"
fi
if [ -n "$DEVICE_ID" ]; then
  set -- -d "$DEVICE_ID" "$@"
fi

echo
printf '%sfvm flutter run -t lib/main_%s.dart --flavor %s%s' "$GREEN" "$ENV" "$ENV" "$RESET"
[ -n "$DEVICE_ID" ] && printf ' %s(%s)%s' "$DIM" "$DEVICE_NAME" "$RESET"
echo
echo

exec fvm flutter run \
  -t "lib/main_${ENV}.dart" \
  --flavor "$ENV" \
  --dart-define-from-file=".config/${ENV}.json" \
  "$@"
