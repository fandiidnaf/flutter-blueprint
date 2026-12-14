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
exec fvm flutter run \
  -t "lib/main_${ENV}.dart" \
  --flavor "$ENV" \
  --dart-define-from-file=".config/${ENV}.json" \
  "$@"
