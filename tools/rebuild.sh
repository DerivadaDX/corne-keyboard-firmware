#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
cd "$(dirname "$0")"

fail() {
  echo "Error: $*" >&2
  exit 1
}

compile_firmware_offline() {
  docker run --rm --platform linux/amd64 --pull=never --network none \
    --cap-drop ALL --security-opt no-new-privileges \
    -v "$PWD/vial-qmk:/src:ro" -v "$build_dir:/out" \
    -e QMK_HOME=/vial-qmk -e QMK_USERSPACE= -e firmware="$firmware" \
    "$toolchain_image" bash -euo pipefail -c '
      mkdir /vial-qmk
      cd /vial-qmk
      cp -R /src/. .
      chmod +x util/uf2conv.py
      make -j4 crkbd/r2g:vial
      cp "$firmware" /out/
    ' || fail "Falló la compilación sin conexión"
}

verify_checksums=yes
if [[ $# != 0 ]]; then
  [[ $# == 1 && $1 == --modificado ]] || fail "Uso: ./build.sh [--modificado]"
  verify_checksums=no
fi

if [[ $verify_checksums == yes ]]; then
  sha256sum --quiet -c SHA256SUMS || fail "Las fuentes no coinciden. Volver a extraer el paquete"
fi

toolchain_image=$(<image.txt)
docker image inspect "$toolchain_image" >/dev/null 2>&1 ||
  fail "Descargar la imagen con: docker pull $toolchain_image"

firmware=crkbd_r2g_vial.uf2
build_dir=$(mktemp -d "$PWD/.compilar.XXXXXXXX")
trap 'rm -rf -- "$build_dir"' EXIT
compile_firmware_offline

if [[ $verify_checksums == yes ]]; then
  (cd "$build_dir" && sha256sum -c ../firmware.sha256) || fail "El firmware no coincide con el publicado"
fi
mv -fT "$build_dir/$firmware" "$firmware"
echo "✓ Firmware compilado: $firmware"
