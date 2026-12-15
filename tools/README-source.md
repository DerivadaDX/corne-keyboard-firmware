# Corne R2G · fuentes correspondientes

Este paquete permite reconstruir `crkbd_r2g_vial.uf2` para RP2040 (`crkbd/r2g:vial`). La versión figura en
el nombre del directorio. No se necesita Git ni descargar código del teclado o sus dependencias.

## Compilar y verificar

En Linux x86-64 con Docker, Bash y coreutils, desde el directorio que contiene este README:

```bash
sha256sum --quiet -c SHA256SUMS
docker pull "$(cat image.txt)"
./build.sh
sha256sum -c firmware.sha256
```

Solo la descarga de la imagen pública requiere conexión. El script verifica las fuentes, compila una copia
en un contenedor sin red y comprueba el SHA-256 del UF2 completo antes de dejarlo junto a este README.
Si al extraer el paquete se perdieron los permisos de ejecución, usar `bash build.sh`. La advertencia de
QMK sobre la ausencia de Git es normal. No ejecutar `make git-submodules`.

Para compilar cambios propios, editar las fuentes en `vial-qmk/` y ejecutar `./build.sh --modificado`.
Esta opción omite ambas comprobaciones de integridad; se espera otro SHA-256.

Para instalar, desconectar el USB antes de conectar o desconectar el TRRS. Con cada mitad por separado,
mantener pulsado reset al conectar el USB, soltarlo y copiar el UF2 al volumen del RP2040. Esperar el
reinicio y desconectar antes de repetir en la otra mitad. No se requiere una clave de firma.

## Procedencia y modificaciones

- `corne-revision.txt`: revisión base de DerivadaDX/corne-keyboard-firmware al compilar, anterior al commit
  de versión. La configuración adaptada del fabricante sustituye `keyboards/crkbd/r2g` y
  `keyboards/crkbd/keymaps/vial` en Vial-QMK.
- `dependencies.txt`: revisiones de Vial-QMK y de los submódulos. Se incluyen las partes necesarias para
  este teclado, los generadores, la configuración, los scripts de enlace y el arranque del RP2040.
- En `vial-qmk/`, `builddefs/build_keyboard.mk` recupera los datos de versión originales de `util/version.h`.
  `util/build_id.py` emite el identificador de 24 bits de esa misma compilación, en vez de sortear otro.
  El generador original se conserva como `util/build_id.upstream.py`.
- `image.txt`, `toolchain.txt` y `toolchain.config`: imagen por digest, versiones, sumas de las bibliotecas
  y configuración de crosstool-NG. La imagen aporta las herramientas y bibliotecas compiladas. Se incluyen
  las fuentes originales de Newlib Nano 4.4.0.20231231 (`libc_nano`, `libm_nano`), Newlib 4.5.0.20241231
  (encabezados), el código ARM de libgcc y los parches de crosstool-NG. No hace falta recompilar el compilador.

## Licencias y atribución

El firmware combinado se distribuye bajo GNU GPL versión 3, sin garantía (`LICENSE`), por ChibiOS/RT en ARM.
Ver `vial-qmk/docs/hardware_keyboard_guidelines.md`. Los componentes conservan sus avisos y licencias,
incluida la opción GPLv2 o posterior. Las rutas siguientes son relativas a `vial-qmk/`.

- Corne: @foostan, Drashna Jaelre y Elliot Powell. Vial: Ilya Zhuravlev y colaboradores. QMK/TMK:
  sus autores respectivos. Ver `LICENSE` y los avisos de cada archivo.
- ChibiOS/RT: Giovanni Di Sirio y colaboradores. HAL, controladores y CMSIS: `lib/chibios/license.txt`,
  `lib/chibios-contrib/AUTHORS.txt` y `Apache-2.0` en la raíz del paquete.
- Raspberry Pi (Trading) Ltd., Pico SDK y arranque: `lib/pico-sdk/LICENSE.TXT`. Se incluyen las fuentes
  de `lib/pico-sdk/src/rp2_common/boot_stage2/` junto al código de arranque incorporado por QMK.
- LUFA: Dean Camera (`lib/lufa/LUFA/License.txt`). FastLED y printf: MIT (`lib/lib8tion/LICENSE`,
  `lib/printf/LICENSE`). FNV: `lib/fnv/README`. Fuente de pantalla: Adafruit GFX (aviso a continuación).
- Newlib y GCC: ver los avisos de las fuentes, `COPYING.NEWLIB` y la excepción `COPYING.RUNTIME` en la raíz.

### Adafruit GFX

Software License Agreement (BSD License)

Copyright (c) 2012 Adafruit Industries.  All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

- Redistributions of source code must retain the above copyright notice,
  this list of conditions and the following disclaimer.
- Redistributions in binary form must reproduce the above copyright notice,
  this list of conditions and the following disclaimer in the documentation
  and/or other materials provided with the distribution.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
POSSIBILITY OF SUCH DAMAGE.
