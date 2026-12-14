#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ROOT_DIR="$(dirname -- "$SCRIPT_DIR")"
CONFIG_DIR="$ROOT_DIR/.config"

for env in dev staging prod; do
  src="$CONFIG_DIR/${env}.example.json"
  dst="$CONFIG_DIR/${env}.json"
  if [ -f "$src" ] && [ ! -f "$dst" ]; then
    cp "$src" "$dst"
    echo "Created .config/${env}.json from ${env}.example.json"
  fi
done
