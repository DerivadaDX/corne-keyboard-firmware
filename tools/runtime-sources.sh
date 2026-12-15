#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "Error: $*" >&2
  exit 1
}

verify_toolchain_versions() {
  local setting
  local expected_settings=(
    "NEWLIB_NANO_VERSION=\"$newlib_nano_version\""
    "NEWLIB_VERSION=\"$newlib_version\""
    "GCC_VERSION=\"$gcc_version\""
  )
  for setting in "${expected_settings[@]}"; do
    grep -Fxq "CT_$setting" "$source_dir/toolchain.config" ||
      fail "Actualizar las fuentes de la herramienta: $setting"
  done
  grep -Fq "${crosstool_revision:0:7} - qmk/qmk_toolchains @ a55a2b0" "$source_dir/toolchain.txt" ||
    fail "Revisar la versión de crosstool-NG"
}

download_verified_archive() (
  local archive=$1 expected_sha256=$2 url=$3
  if [[ -f $archive ]]; then
    echo "$expected_sha256  $archive" | sha256sum --quiet -c - ||
      fail "Borrar .build/cache/$archive y reintentar"
    return
  fi

  local temporary_file
  temporary_file=$(mktemp .descarga.XXXXXXXX)
  trap 'rm -f -- "$temporary_file"' EXIT
  curl -fLsS --retry 2 "$url" -o "$temporary_file" || fail "No se pudo descargar $url"
  echo "$expected_sha256  $temporary_file" | sha256sum --quiet -c - ||
    fail "SHA-256 incorrecto para $archive"
  mv "$temporary_file" "$archive"
)

download_runtime_sources() {
  local newlib_url=https://sourceware.org/pub/newlib
  download_verified_archive "$newlib_nano_archive" \
    0c166a39e1bf0951dfafcd68949fe0e4b6d3658081d6282f39aeefc6310f2f13 \
    "$newlib_url/$newlib_nano_archive"
  download_verified_archive "$newlib_archive" \
    33f12605e0054965996c25c1382b3e463b0af91799001f5bb8c0630f2ec8c852 \
    "$newlib_url/$newlib_archive"
  download_verified_archive "$gcc_dir.tar.xz" \
    438fd996826b0c82485a29da03a72d71d6e3541a83ec702df4271f6fe025d24e \
    "https://ftp.gnu.org/gnu/gcc/$gcc_dir/$gcc_dir.tar.xz"
  download_verified_archive "$crosstool_dir.tar.gz" \
    a1ce01fbc0a6dc83b9dab3898f85c6dee479a1e56a81833468b7fa1a82c0bed3 \
    "https://codeload.github.com/crosstool-ng/crosstool-ng/tar.gz/$crosstool_revision"
}

collect_runtime_sources() {
  mkdir "$source_dir/newlib"
  cp "$newlib_nano_archive" "$newlib_archive" "$source_dir/newlib/"
  tar -xzf "$crosstool_dir.tar.gz" -C "$source_dir" \
    "$crosstool_dir"/COPYING \
    "$crosstool_dir"/packages/newlib/{"$newlib_nano_version","$newlib_version"} \
    "$crosstool_dir/packages/gcc/$gcc_version" \
    "$crosstool_dir"/scripts/build/{libc/newlib,companion_libs/350-newlib_nano,cc/gcc}.sh
  tar -xJf "$gcc_dir.tar.xz" -C "$source_dir" \
    --wildcards --no-wildcards-match-slash --no-recursion \
    "$gcc_dir"/{'COPYING*',include/longlong.h,libgcc/'*',libgcc/config/arm/'*',libgcc/soft-fp/'*'} \
    "$gcc_dir"/libgcc/config/{t-softfp,t-softfp-sfdf}
}

source_dir=$(realpath -e "$1")
cd "$(dirname "$0")/.."
mkdir -p .build/cache
cd .build/cache

# Versiones y sumas de packages/ en crosstool-NG, fijado por qmk/qmk_toolchains.
crosstool_revision=7f9d7043cc3f39bbcd0e197fff0142c383a5b751
newlib_nano_version=4.4.0.20231231
newlib_version=4.5.0.20241231
gcc_version=15.2.0

newlib_nano_archive="newlib-$newlib_nano_version.tar.gz"
newlib_archive="newlib-$newlib_version.tar.gz"
gcc_dir="gcc-$gcc_version"
crosstool_dir="crosstool-ng-$crosstool_revision"

verify_toolchain_versions
download_runtime_sources
collect_runtime_sources
