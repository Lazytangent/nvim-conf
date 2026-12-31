#!/usr/bin/env bash
# Run the headless checks against this checkout, not ~/.config/nvim.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
ln -s "$root" "$tmp/nvim"
for file in "$root"/tests/*_spec.lua; do
  echo "== $(basename "$file")"
  SPEC=$file XDG_CONFIG_HOME=$tmp timeout 120 nvim --headless -i NONE -n \
    -c "luafile $root/tests/runner.lua"
done
