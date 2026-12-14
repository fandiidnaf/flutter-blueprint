#!/bin/zsh

set -euo pipefail

GREEN='\033[0;32m'
NC='\033[0m'

SCRIPT_DIR="${0:A:h}"
cd "$SCRIPT_DIR"

echo "${GREEN}--> Ensuring local environment configs (.config/*.json)${NC}"
./tool/setup_env.sh

echo
echo "${GREEN}--> Getting Root Dependencies${NC}"
fvm flutter pub get

if [ -d "packages/app_lints" ]; then
  echo
  echo "${GREEN}--> Getting packages/app_lints${NC}"
  fvm flutter pub get -C packages/app_lints
fi

if [ -d "lib/l10n" ]; then
  echo
  echo "${GREEN}--> Generating Localizations (gen-l10n)${NC}"
  fvm flutter gen-l10n
fi

echo
echo "${GREEN}--> Project initialized successfully!${NC}"
