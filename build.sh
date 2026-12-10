#!/usr/bin/env bash
set -euo pipefail

# Compila el firmware Vial-QMK del Corne R2G dentro de la imagen Docker.
# Usar mediante `make build`, que define IMAGE y crea la imagen si falta.

KEYBOARD="crkbd/r2g"
KEYMAP="vial"
ARTIFACT="${KEYBOARD//\//_}_${KEYMAP}.uf2"

: "${IMAGE:?Error: IMAGE no está definida; ejecute make build}"

PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$PROJECT_ROOT/.build"
rm -f "$PROJECT_ROOT/.build/$ARTIFACT"

echo "Compilando $KEYBOARD:$KEYMAP con la imagen $IMAGE..."
docker run --rm \
  --volume "$PROJECT_ROOT/crkbd:/src/crkbd:ro" \
  --volume "$PROJECT_ROOT/.build:/out" \
  --env KEYBOARD="$KEYBOARD" \
  --env KEYMAP="$KEYMAP" \
  --env ARTIFACT="$ARTIFACT" \
  "$IMAGE" \
  bash -euo pipefail -c '
    cd /vial-qmk
    mkdir -p keyboards/crkbd/keymaps
    rm -rf keyboards/crkbd/keymaps/vial keyboards/crkbd/r2g
    cp -a /src/crkbd/keymaps/vial keyboards/crkbd/keymaps/vial
    cp -a /src/crkbd/r2g keyboards/crkbd/r2g
    make "$KEYBOARD:$KEYMAP"
    cp "$ARTIFACT" /out/
  '

if [[ ! -s "$PROJECT_ROOT/.build/$ARTIFACT" ]]; then
  echo "Error: no se generó el firmware .build/$ARTIFACT" >&2
  exit 1
fi

echo "✓ Firmware compilado: .build/$ARTIFACT"
