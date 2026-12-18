#!/usr/bin/env bash
set -euo pipefail
cd /vial-qmk

fail() {
  echo "Error: $*" >&2
  exit 1
}

record_dependency_revisions() {
  local submodule revision repository_url
  [[ $(git rev-parse HEAD) == "$VIAL_QMK_REF" ]] || fail "Revisión de Vial-QMK incorrecta; ejecutar make image"
  printf 'vial-kb/vial-qmk %s\n' "$VIAL_QMK_REF"
  for submodule in chibios chibios-contrib pico-sdk lufa printf; do
    revision=$(git -C "lib/$submodule" rev-parse HEAD)
    [[ $revision == "$(git rev-parse "HEAD:lib/$submodule")" ]] || fail "Revisión incorrecta de $submodule"
    repository_url=$(git config -f .gitmodules "submodule.lib/$submodule.url")
    printf '%s %s %s\n' "$submodule" "$revision" "$repository_url"
  done
}

record_linked_libraries() {
  local library library_path
  for library in libc_nano.a libm_nano.a libgcc.a; do
    library_path=$(arm-none-eabi-gcc -mcpu=cortex-m0plus -mthumb -print-file-name="$library")
    grep -Fqx "LOAD $library_path" /tmp/firmware.map || fail "Revisar el enlace de $library y sus fuentes"
    sha256sum "$library_path"
  done
}

collect_toolchain_metadata() {
  bzcat /opt/qmk/share/arm-none-eabi-ct-ng.config.bz2 > "$source_dir/toolchain.config"
  {
    arm-none-eabi-gcc --version
    arm-none-eabi-ld --version
    echo "QMK CLI $(qmk --version)"
    python3 --version
    make --version
    record_linked_libraries
  } > "$source_dir/toolchain.txt"
  cp /usr/share/common-licenses/{Apache-2.0,GPL-2} \
    /opt/qmk/share/licenses/{gcc/COPYING.RUNTIME,newlib-nano/COPYING.NEWLIB} "$source_dir/"
}

copy_compiler_dependencies() {
  local dependency_list=/tmp/inputs
  find .build -name '*.d' ! -name info_deps.d -exec cat {} + |
    awk '{for (i=1; i<=NF; i++) if ($i ~ /^[a-z].*\.(c|h|inc|S)$/) print $i}' |
    sort -u |
    xargs -r realpath -e --relative-to=. |
    sort -u > "$dependency_list"
  if [[ ! -s $dependency_list ]] || grep -Eq '^(\.\.|/)' "$dependency_list"; then
    fail "Dependencias de compilación no válidas"
  fi
  tar -cf - -T "$dependency_list" | tar -xf - -C "$vial_qmk_dir"
}

copy_qmk_build_inputs() {
  cp -a --parents \
    Makefile paths.mk requirements*.txt LICENSE license_*.md docs/hardware_keyboard_guidelines.md \
    builddefs/{build_json,build_keyboard,build_vial,common_*,converters,disable_features}.mk \
    builddefs/{generic_features,message,show_options,support}.mk \
    data layouts/default/split_3x{5,6}_3 quantum/{logging/print,nvm/rules}.mk \
    tmk_core/protocol.mk tmk_core/protocol/chibios/chibios.mk \
    keyboards/crkbd/{crkbd.c,info.json,post_config.h,readme.md,r2g,keymaps/vial,lib/glcdfont.c} \
    util/{uf2conv.py,uf2families.json,build_id.py,vial_generate_definition.py} \
    lib/fnv/README lib/lib8tion/LICENSE lib/lufa/LUFA/License.txt lib/printf/LICENSE \
    "$vial_qmk_dir/"
  git ls-files -z lib/python ':!lib/python/qmk/tests' |
    tar --null -T - -cf - |
    tar -xf - -C "$vial_qmk_dir"
}

copy_rp2040_build_inputs() {
  local startup_dir=os/common/startup/ARMCMx/compilers/GCC
  cp -a --parents \
    platforms/common.mk platforms/chibios/*.mk platforms/chibios/vendors/RP \
    platforms/chibios/boards/{GENERIC_PROMICRO_RP2040,GENERIC_RP_RP2040,common/configs,common/ld/RP2040*.ld} \
    lib/pico-sdk/{LICENSE.TXT,src/common/pico_base} \
    lib/pico-sdk/src/rp2_common/{boot_stage2,pico_divider,pico_int64_ops,hardware_divider,pico_platform} \
    lib/chibios/{license.txt,os/license,os/rt/rt.mk,os/oslib/oslib.mk,os/various/pico_bindings} \
    lib/chibios/os/common/{ports/ARMv6-M-RP2,startup/ARMCMx/devices/RP2040} \
    lib/chibios/"$startup_dir"/{crt0_v6m.S,vectors.S,startup_defs.h,mk/startup_rp2040.mk,ld/rules*.ld} \
    lib/chibios/os/hal/{hal.mk,lib/streams/streams.mk,osal/rt-nil/osal.mk} \
    lib/chibios-contrib/{AUTHORS.txt,os/hal/hal.mk} \
    lib/chibios-contrib/"$startup_dir"/ld/RP2040_rules_code_with_boot2.ld \
    lib/{chibios,chibios-contrib}/os/hal/ports/RP \
    "$vial_qmk_dir/"
}

preserve_build_identity() {
  local version_header=.build/obj_crkbd_r2g_vial/src/version.h
  local build_id rule_line
  local keyboard_makefile="$vial_qmk_dir/builddefs/build_keyboard.mk"
  # shellcheck disable=SC2016
  local version_rule='$(shell $(QMK_BIN) generate-version-h $(VERSION_H_FLAGS) -q -o $(INTERMEDIATE_OUTPUT)/src/version.h)'
  build_id=$(sed -nE 's/^#define BUILD_ID \(\(uint32_t\)(0x00[0-9A-F]{6})\)$/\1/p' "$version_header")
  [[ $build_id =~ ^0x00[0-9A-F]{6}$ ]] || fail "No se pudo recuperar un único BUILD_ID de $version_header"

  if ! rule_line=$(grep -nFx "$version_rule" "$keyboard_makefile" | cut -d: -f1) ||
    [[ ! $rule_line =~ ^[0-9]+$ ]]; then
    fail "Se esperaba una única regla generate-version-h en $keyboard_makefile"
  fi

  sed '/^#define BUILD_ID /d' "$version_header" > "$vial_qmk_dir/util/version.h"
  mv "$vial_qmk_dir/util/build_id.py" "$vial_qmk_dir/util/build_id.upstream.py"
  printf '# Corne: identificador de la compilación original.\nprint("#define BUILD_ID ((uint32_t)%s)")\n' \
    "$build_id" > "$vial_qmk_dir/util/build_id.py"
  # shellcheck disable=SC2016
  sed -i "${rule_line}"'c\$(shell cp util/version.h $(INTERMEDIATE_OUTPUT)/src/version.h)' "$keyboard_makefile"
  echo "✓ Fuentes recopiladas con BUILD_ID $build_id"
}

source_dir=/out/source
vial_qmk_dir=$source_dir/vial-qmk
record_dependency_revisions > "$source_dir/dependencies.txt"
collect_toolchain_metadata
mkdir "$vial_qmk_dir"
copy_compiler_dependencies
copy_qmk_build_inputs
copy_rp2040_build_inputs
preserve_build_identity
