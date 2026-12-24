#!/usr/bin/env bash
# Fails unless the wj built from ci.yml WINDJAMMER_REF carries the source key pinned in wj.toml.
set -euo pipefail
wj=${1:?usage: check-toolchain-pin.sh <built wj> [wj.toml]}
toml=${2:-wj.toml}
key() { grep -E '^wj *= *"' | head -1 | cut -d'"' -f2; }
pin=$(key < "$toml")
built=$("$wj" doctor --pin | key)
if [ -z "$pin" ] || [ "$pin" != "$built" ]; then
  echo "::error::toolchain pins disagree: $toml has '$pin', the wj built from WINDJAMMER_REF has '$built' (wj doctor --pin). Bump both together."
  exit 1
fi
echo "toolchain pin ok: $pin"
