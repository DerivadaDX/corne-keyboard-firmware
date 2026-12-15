#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

fail() {
  echo "Error: $*" >&2
  exit 1
}

copy_tracked_keyboard_sources() {
  local invalid_path
  git ls-files -z -- crkbd/{r2g,keymaps/vial} |
    tar --null --no-recursion -T - -cf - |
    tar -xf - -C "$build_dir"
  invalid_path=$(find "$build_dir/crkbd" ! -type d ! -type f -print -quit)
  [[ -z $invalid_path ]] || fail "Quitar enlaces o archivos especiales de crkbd: $invalid_path"
}

verify_builder_image() {
  local base_image=$1 base_layers builder_layers
  local layer_format='{{range .RootFS.Layers}}{{println .}}{{end}}'
  docker image inspect "$base_image" >/dev/null 2>&1 || docker pull "$base_image"
  base_layers=$(docker image inspect --format "$layer_format" "$base_image")
  builder_layers=$(docker image inspect --format "$layer_format" "$IMAGE")
  [[ $builder_layers == "$base_layers"* ]] || fail "La imagen no usa la base fijada; ejecutar make image"
}

prepare_source_collection() {
  local toolchain_image
  copy_tracked_keyboard_sources
  toolchain_image=$(awk '/^FROM / {print $2}' Dockerfile)
  verify_builder_image "$toolchain_image"
  mkdir "$source_dir"
  install -m644 LICENSE "$source_dir/"
  printf '%s\n' "$toolchain_image" > "$source_dir/image.txt"
  git rev-parse HEAD > "$source_dir/corne-revision.txt"
}

compile_firmware() {
  local keyboard_dir=$1
  echo "Compilando crkbd/r2g:vial con $IMAGE..."
  docker run --rm --network none \
    -v "$keyboard_dir:/src/crkbd:ro" -v "$PWD/tools:/tools:ro" -v "$build_dir:/out" \
    -e VIAL_QMK_REF -e collect_sources="$collect_sources" -e firmware="$firmware" \
    "$IMAGE" bash -euo pipefail -c '
      cd /vial-qmk
      rm -rf .build keyboards/crkbd/{keymaps/vial,r2g}
      rm -f "$firmware"
      mkdir -p keyboards/crkbd/keymaps
      cp -a /src/crkbd/keymaps/vial keyboards/crkbd/keymaps/
      cp -a /src/crkbd/r2g keyboards/crkbd/
      if [[ $collect_sources == yes ]]; then
        export LDFLAGS=-Wl,-Map=/tmp/firmware.map
      fi
      make -j4 crkbd/r2g:vial
      cp "$firmware" /out/
      if [[ $collect_sources == yes ]]; then
        trap "chown -R --reference=/out /out/source" EXIT
        bash /tools/collect-source.sh
      fi
    '
  [[ -s $build_dir/$firmware ]] || fail "No se generó $firmware"
}

generate_checksums() (
  cd "$build_dir"
  sha256sum "$firmware" > source/firmware.sha256
  cd source
  find . -type f -print0 | sort -z | xargs -0 sha256sum > ../manifest
  mv ../manifest SHA256SUMS
)

prepare_source_distribution() {
  bash tools/runtime-sources.sh "$source_dir"
  install -m755 tools/rebuild.sh "$source_dir/build.sh"
  install -m644 tools/README-source.md "$source_dir/README.md"
  generate_checksums
}

package_local_release() {
  local output_dir=".build/sources/$TAG.${build_dir##*.}"
  local attachments_dir="$build_dir/adjuntos"
  mkdir -p .build/sources
  bash tools/package.sh "$source_dir" "$TAG" "$attachments_dir"
  mv "$build_dir/$firmware" "$attachments_dir/"
  mv -T "$attachments_dir" "$output_dir"
  echo "✓ Firmware y fuentes: $output_dir"
}

: "${IMAGE:?Ejecutar make build o make source}"
firmware=crkbd_r2g_vial.uf2
mkdir -p .build
build_dir=$(mktemp -d "$PWD/.build/compilar.XXXXXXXX")
trap 'rm -rf -- "$build_dir"' EXIT

if [[ ${1:-} != source && -z ${COLLECT_DIR:-} ]]; then
  collect_sources=no
  compile_firmware "$PWD/crkbd"
  mv -fT "$build_dir/$firmware" ".build/$firmware"
  echo "✓ Firmware compilado: .build/$firmware"
  exit
fi

if [[ -z ${COLLECT_DIR:-} ]]; then
  [[ ${TAG:-} =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Ejecutar make source TAG=vX.Y.Z"
fi

collect_sources=yes
source_dir=$build_dir/source
prepare_source_collection
compile_firmware "$build_dir/crkbd"
prepare_source_distribution
if [[ -n ${COLLECT_DIR:-} ]]; then
  mv "$build_dir/$firmware" "$source_dir" "$COLLECT_DIR/"
else
  package_local_release
fi
