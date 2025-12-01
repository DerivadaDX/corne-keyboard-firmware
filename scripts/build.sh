#!/usr/bin/env zsh
set -euo pipefail

# Build QMK firmware for Corne R2G with Elite Pi conversion
# Requires QMK environment installed and qmk in PATH

KEYBOARD="crkbd/r2g"
KEYMAP="default"
# EXTRA="CONVERT_TO=elite_pi"
EXTRA=""

# Opcional: override mediante variables de entorno
: ${KEYBOARD:=$KEYBOARD}
: ${KEYMAP:=$KEYMAP}
: ${EXTRA:=${EXTRA}}

# Activar ambiente conda
if command -v conda >/dev/null 2>&1; then
  eval "$(conda shell.zsh hook)"
  conda activate qmk
else
  echo "Error: conda no está disponible" >&2
  exit 1
fi

# Obtener la ubicación de QMK
qmk_root_dir="$(qmk config user.qmk_home | cut -d'=' -f2)"

if [[ -z "$qmk_root_dir" || ! -d "$qmk_root_dir" ]]; then
  echo "No se detectó la raíz de QMK. Configure QMK con: qmk setup -H ./qmk_firmware" >&2
  exit 1
fi

echo "Usando QMK en: $qmk_root_dir"

# Copiar fuentes al árbol de QMK antes de compilar
mkdir -p "$qmk_root_dir/keyboards/crkbd"
rsync -a --delete ./crkbd/ "$qmk_root_dir/keyboards/crkbd/"
echo "Fuentes copiadas a $qmk_root_dir/keyboards/crkbd"

# Compilar
if [[ -n "$EXTRA" ]]; then
  qmk compile -kb "$KEYBOARD" -km "$KEYMAP" -e "$EXTRA"
else
  qmk compile -kb "$KEYBOARD" -km "$KEYMAP"
fi

# Copiar el artefacto resultante a ./firmware
artifact="$(ls -1 "$qmk_root_dir"/*.{hex,bin,uf2}(N[1]) 2>/dev/null || true)"
if [[ -z "$artifact" ]]; then
  artifact="$(ls -1 *.{hex,bin,uf2}(N[1]) 2>/dev/null || true)"
fi

if [[ -n "$artifact" ]]; then
  mkdir -p ./firmware
  mv -v "$artifact" ./firmware/
  echo "✓ Firmware compilado: $artifact"
  echo "✓ Movido a ./firmware/"
else
  echo "No se encontró artefacto de firmware (.hex, .bin, .uf2)" >&2
  echo "Verifique la salida de QMK." >&2
  exit 1
fi
