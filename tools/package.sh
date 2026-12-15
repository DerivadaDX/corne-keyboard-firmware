#!/usr/bin/env bash
set -Eeuo pipefail

fail() {
  echo "Error: $*" >&2
  exit 1
}

check_packaging_tools() {
  local tool
  for tool in zip unzip tar gzip; do
    command -v "$tool" >/dev/null || fail "Instalar $tool para empaquetar las fuentes"
  done
  unset ZIPOPT UNZIP UNZIPOPT TAR_OPTIONS
}

validate_source_tree() {
  local invalid_path first_file
  invalid_path=$(find "$source_dir" \( -name .git -o ! -type d ! -type f \) -print -quit)
  [[ -z $invalid_path ]] || fail "Quitar metadatos Git, enlaces o archivos especiales: $invalid_path"
  first_file=$(find "$source_dir" -type f -print -quit)
  [[ -n $first_file ]] || fail "El directorio de fuentes está vacío"
}

create_archives() {
  cp -a -- "$source_dir" "$package_name"
  zip -q -X -MM -r -y "$zip_archive" "$package_name"
  tar --owner=0 --group=0 --numeric-owner --hard-dereference -czf "$tar_archive" "$package_name"
}

verify_archives() {
  local archive
  unzip -tqq "$zip_archive"
  tar -tzf "$tar_archive" >/dev/null
  for archive in "$zip_archive" "$tar_archive"; do
    [[ -s $archive && ! -d $output_dir/$archive ]] || fail "Revisar la salida $output_dir/$archive"
  done
}

save_archives() {
  local zip_path="$output_dir/$zip_archive" backup="$staging_dir/anterior.zip"
  if [[ -e $zip_path || -L $zip_path ]]; then
    ln -PT -- "$zip_path" "$backup"
  fi

  mv -fT "$zip_archive" "$zip_path"
  if ! mv -fT "$tar_archive" "$output_dir/$tar_archive"; then
    if [[ -e $backup || -L $backup ]]; then
      if ! mv -fT "$backup" "$zip_path"; then
        trap - EXIT
        fail "No se pudo guardar $tar_archive ni restaurar $zip_archive. El ZIP anterior se conservó en $backup"
      fi
    else
      rm -f -- "$zip_path"
    fi
    fail "No se pudo guardar $tar_archive en $output_dir"
  fi
}

[[ $# == 3 && -n $1 && -n $3 ]] || fail "Uso: tools/package.sh FUENTES vX.Y.Z SALIDA"
[[ $2 =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Usar una etiqueta de versión como v2.5.0"
[[ -d $1 && ! -L $1 ]] || fail "Seleccionar un directorio de fuentes válido, sin enlaces"
source_dir=$(realpath -e -- "$1")
output_dir=$(realpath -m -- "$3")
[[ $source_dir != / && $output_dir/ != "$source_dir/"* ]] || fail "Elegir una salida fuera de las fuentes"

package_name=corne-$2-source
zip_archive=$package_name.zip
tar_archive=$package_name.tar.gz
check_packaging_tools
validate_source_tree

trap 'fail "No se pudieron empaquetar las fuentes. Revisar permisos y espacio disponible"' ERR
mkdir -p -- "$output_dir"
staging_dir=$(mktemp -d "$output_dir/.empaquetar.XXXXXXXX")
trap 'rm -rf -- "$staging_dir"' EXIT
cd "$staging_dir"

create_archives
verify_archives
save_archives
echo "✓ Fuentes empaquetadas: $zip_archive y $tar_archive"
