#!/usr/bin/env zsh
set -euo pipefail

# Build QMK firmware for Corne R2G with Elite Pi conversion
# Requires QMK environment installed and qmk in PATH

KEYBOARD="crkbd/r2g"
KEYMAP="default"
EXTRA="CONVERT_TO=elite_pi"

# Opcional: override mediante variables de entorno
: ${KEYBOARD:=$KEYBOARD}
: ${KEYMAP:=$KEYMAP}
: ${EXTRA:=$EXTRA}

# Copiar fuentes al árbol de QMK antes de compilar
if command -v qmk >/dev/null 2>&1; then
  qmk_root_dir="$(qmk doctor 2>/dev/null | awk -F': ' '/QMK Firmware directory/ {print $2}')"
fi

if [[ -z "${qmk_root_dir:-}" || ! -d "$qmk_root_dir" ]]; then
  echo "No se detectó la raíz de QMK automáticamente. Configure QMK o copie manualmente ./crkbd a qmk_firmware/keyboards/crkbd" >&2
else
  mkdir -p "$qmk_root_dir/keyboards/crkbd"
  rsync -a --delete ./crkbd/ "$qmk_root_dir/keyboards/crkbd/"
  echo "Fuentes copiadas a $qmk_root_dir/keyboards/crkbd"
fi

# Compilar
qmk compile -kb "$KEYBOARD" -km "$KEYMAP" -e "$EXTRA"

# Copiar el UF2 resultante a ./firmware
artifact="$(ls -1 "$qmk_root_dir"/*.uf2(N[1]) 2>/dev/null || true)"
if [[ -z "$artifact" ]]; then
  artifact="$(ls -1 *.uf2(N[1]) 2>/dev/null || true)"
fi

if [[ -n "$artifact" ]]; then
  mkdir -p ./firmware
  cp -v "$artifact" ./firmware/
  echo "Copiado $artifact a ./firmware/"
else
  echo "No se encontró artefacto UF2. Verifique la salida de QMK." >&2
fi
