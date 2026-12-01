#!/usr/bin/env zsh
set -euo pipefail

# Build Vial-QMK firmware for Corne R2G
# Requires conda environment with QMK and system ARM toolchain

KEYBOARD="crkbd/r2g"
KEYMAP="vial"

# Activar ambiente conda
if command -v conda >/dev/null 2>&1; then
  eval "$(conda shell.zsh hook)"
  conda activate qmk
else
  echo "Error: conda no está disponible" >&2
  exit 1
fi

# Directorio de vial-qmk
PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
VIAL_QMK_DIR="/home/derivadadx/Drives/Datos/Desarrollo/vial-kb/vial-qmk/"

if [[ ! -d "$VIAL_QMK_DIR" ]]; then
  echo "Error: vial-qmk no encontrado en $VIAL_QMK_DIR" >&2
  echo "Ejecute: git clone https://github.com/vial-kb/vial-qmk.git" >&2
  exit 1
fi

if ! vial_git_prefix="$(git -C "$VIAL_QMK_DIR" rev-parse --show-prefix)" || [[ -n "$vial_git_prefix" ]]; then
  echo "Error: $VIAL_QMK_DIR no es la raíz de un repositorio Git" >&2
  exit 1
fi

vial_status="$(git -C "$VIAL_QMK_DIR" status --porcelain --untracked-files=all --ignore-submodules=none)"
if [[ -n "$vial_status" ]]; then
  echo "Error: el repositorio Vial-QMK tiene cambios locales. No se copiaron archivos." >&2
  exit 1
fi

echo "Usando Vial-QMK en: $VIAL_QMK_DIR"

# Copiar fuentes al árbol de Vial-QMK antes de compilar
mkdir -p "$VIAL_QMK_DIR/keyboards/crkbd/keymaps"
rsync -a --delete "$PROJECT_ROOT/crkbd/keymaps/vial/" "$VIAL_QMK_DIR/keyboards/crkbd/keymaps/vial/"
rsync -a --delete "$PROJECT_ROOT/crkbd/r2g/" "$VIAL_QMK_DIR/keyboards/crkbd/r2g/"
echo "Fuentes copiadas a $VIAL_QMK_DIR/keyboards/crkbd (keymaps/vial y r2g)"

# Cambiar al directorio de vial-qmk y compilar
cd "$VIAL_QMK_DIR"

# Compilar con make
echo "Compilando $KEYBOARD:$KEYMAP..."
make "$KEYBOARD:$KEYMAP"

# Mover el artefacto resultante a ./.build
artifact="$(ls -1 "${KEYBOARD//\//_}_${KEYMAP}.uf2" 2>/dev/null || true)"

if [[ -n "$artifact" && -f "$artifact" ]]; then
  mkdir -p "$PROJECT_ROOT/.build"
  mv -v "$artifact" "$PROJECT_ROOT/.build/"
  echo "✓ Firmware compilado: $artifact"
  echo "✓ Movido a $PROJECT_ROOT/.build/"
else
  echo "No se encontró artefacto de firmware (.uf2)" >&2
  echo "Verifique la salida de make." >&2
  exit 1
fi

# Limpiar y restaurar el repositorio vial-qmk
echo "Limpiando y restaurando vial-qmk..."
cd "$VIAL_QMK_DIR"
git restore .
git clean -fd
echo "✓ vial-qmk limpio y restaurado"
