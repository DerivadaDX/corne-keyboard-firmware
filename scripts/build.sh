#!/usr/bin/env zsh
set -euo pipefail

# Build QMK firmware for Corne R2G with Elite Pi conversion
# Requires QMK environment installed and qmk in PATH

KEYBOARD="crkbd/r2g"
KEYMAP="default"
EXTRA="CONVERT_TO=elite_pi"

# Optional: allow overriding via env vars
KEYBOARD=${KEYBOARD:${KEYBOARD}}
KEYMAP=${KEYMAP:${KEYMAP}}
EXTRA=${EXTRA:${EXTRA}}

# Run build
qmk compile -kb "$KEYBOARD" -km "$KEYMAP" -e "$EXTRA"

# Copy resulting UF2 to firmware folder if found in qmk_firmware root
artifact="$(ls -1 *.uf2(N[1]) 2>/dev/null || true)"
if [[ -z "$artifact" ]]; then
  # Try common QMK output path
  artifact="$(ls -1 ../*.uf2(N[1]) 2>/dev/null || true)"
fi

if [[ -n "$artifact" ]]; then
  mkdir -p ./firmware
  cp -v "$artifact" ./firmware/
  echo "Copied $artifact to ./firmware/"
else
  echo "No UF2 artifact found. Ensure qmk outputs to current dir."
fi
