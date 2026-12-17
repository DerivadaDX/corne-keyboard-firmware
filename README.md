<h1 align="center">Corne Keyboard Firmware</h1>

<p align="center">
  <a href="https://github.com/DerivadaDX/corne-keyboard-firmware/releases/latest"><img src="https://img.shields.io/github/v/release/DerivadaDX/corne-keyboard-firmware" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/DerivadaDX/corne-keyboard-firmware" alt="Licencia GPL-3.0"></a>
</p>

Este repositorio contiene la configuración y firmware QMK + Vial para el teclado Corne (crkbd) con microcontrolador
RP2040.

<p align="center">
  <img src="docs/corne.webp" width="800" alt="Teclado Corne dividido en dos mitades, con teclas negras y detalles en rosa a la izquierda y celeste a la derecha">
</p>

## Distribución de teclas

Los diagramas muestran las asignaciones del [firmware](crkbd/keymaps/vial/keymap.c) con la distribución
**Español (Latinoamérica)** seleccionada en el sistema operativo.

**Leyenda:** las teclas rosas son modificadores y las celestes cambian de capa. El azul oscuro con una flecha
hacia abajo indica qué teclas se mantienen presionadas. El borde discontinuo indica que se conserva la función
de la capa inferior. Las teclas grises están inactivas y `KP` identifica el teclado numérico.

### Base

Se usa la distribución QWERTY con `Ñ`. Para cambiar de capa, se mantiene presionada `Lower`, `Raise` o ambas.

![Capa base del Corne con Tab a la izquierda y las teclas de pulgar Lower y Raise, que juntas activan Adjust](docs/layer-0.svg)

### Lower

Al mantener presionada `Lower`, se accede a los números, las flechas y las teclas de navegación.

![Capa Lower con los números del 1 al 0 en la fila superior y las flechas y las teclas de navegación a la derecha](docs/layer-1.svg)

### Raise

Al mantener presionada `Raise`, se accede a las teclas de función y los símbolos. `F6` y `F7` se dejaron
sin asignar intencionalmente.

![Capa Raise con F1 a F5 y F8 a F12 a la izquierda y símbolos como los signos de interrogación y las llaves a la derecha](docs/layer-2.svg)

### Adjust

Al mantener presionadas `Lower` y `Raise` al mismo tiempo, se puede encender o apagar la iluminación RGB
y usar el teclado numérico.

![Capa Adjust con el control RGB a la izquierda y el teclado numérico a la derecha, con el cero en el pulgar derecho](docs/layer-3.svg)

### Regenerar los diagramas

Se requiere Python 3.10 o posterior, sin paquetes adicionales. Desde la raíz del repositorio, ejecutar:

```bash
make diagrams
```

El [generador](tools/generate-keymap-diagrams.py) actualiza los cuatro SVG de `docs/` a partir de `keymap.c`,
`keyboard.json` y `vial.json`. Los cambios realizados en Vial quedan fuera de los diagramas.

## Estructura del repositorio

- `crkbd/`: fuentes del teclado para Vial-QMK
  - `keymaps/vial/`: configuración del keymap Vial
  - `r2g/`: definición del hardware (keyboard.json, r2g.c)
- `docs/`: foto del teclado y diagramas de las capas
- `Dockerfile`: imagen de compilación con QMK CLI, toolchain ARM y Vial-QMK
- `Makefile`: comandos de compilación, empaquetado, publicación y generación de diagramas
- `tools/`: scripts de compilación, recopilación de fuentes, empaquetado, reconstrucción, release y generación de diagramas
  - `README-source.md`: instrucciones que se distribuyen junto a las fuentes
- `.build/`: resultados y caché local, fuera del control de versiones

## Requisitos previos

- Linux x86-64, Bash, `git`, `make` y GNU coreutils
- Docker (funciona en modo rootless)
- Para empaquetar: `curl`, GNU `tar`, `gzip`, `xz`, `zip` y `unzip`
- Para publicar: Node.js con npm y GitHub CLI (`gh`) autenticado

## Compilar el firmware

```bash
make build
```

Si la imagen no existe, `make build` la crea primero con `make image`. Esa primera vez descarga la imagen base
`ghcr.io/qmk/qmk_cli` fijada por digest en `Dockerfile` y clona Vial-QMK con sus submódulos.
Para prepararla de antemano o actualizar una imagen anterior, ejecutar `make image`.
Las compilaciones siguientes reutilizan la imagen.

En cada compilación, un contenedor descartable:

1. Monta `./crkbd` en solo lectura y un directorio temporal como salida
2. Copia las fuentes a `keyboards/crkbd` dentro del árbol de Vial-QMK de la imagen
3. Compila el firmware con `make crkbd/r2g:vial`
4. Deja el archivo resultante en `.build/crkbd_r2g_vial.uf2`

## Actualizar Vial-QMK

La versión de Vial-QMK está fijada por commit en la variable `VIAL_QMK_REF` del `Makefile`, y la imagen se etiqueta
como `corne-firmware-builder:<primeros 12 caracteres del commit>`. Para probar otra versión:

```bash
make build VIAL_QMK_REF=<commit>
```

Si funciona, actualizar el valor de `VIAL_QMK_REF` en el `Makefile`. Las imágenes de versiones anteriores pueden
borrarse con `docker image rm corne-firmware-builder:<tag>`.

## Generar el firmware y las fuentes

```bash
make source TAG=v2.6.0
```

Usar la versión deseada. El comando no crea tags ni publica cambios. Compila una sola vez con los archivos
de `crkbd/` bajo control de versiones y deja los tres adjuntos en un directorio nuevo de `.build/sources/`:

- `crkbd_r2g_vial.uf2`
- `corne-v2.6.0-source.zip`
- `corne-v2.6.0-source.tar.gz`

Los dos paquetes contienen las mismas fuentes del teclado, Vial-QMK y las partes necesarias de ChibiOS,
ChibiOS-Contrib, Pico SDK, LUFA y printf. Incluyen las fuentes de Newlib y Newlib Nano, código de libgcc,
licencias, revisiones, configuración de las herramientas y el `BUILD_ID` de esa compilación. Las descargas
adicionales se verifican por SHA-256 y se reutilizan desde `.build/cache/`. `make build` no las necesita.

## Reconstruir el firmware sin conexión

Extraer uno de los paquetes de fuentes y, desde el directorio que contiene su `README.md`, ejecutar:

```bash
sha256sum --quiet -c SHA256SUMS
docker pull "$(cat image.txt)"
./build.sh
sha256sum -c firmware.sha256
```

Solo se necesita conexión para obtener la imagen pública indicada por su digest. El script compila las
fuentes extraídas en un contenedor sin red y comprueba el UF2 completo. Para verificar también el firmware
descargado, ejecutar `sha256sum -c firmware.sha256` con ese UF2 junto al manifiesto antes de reconstruir.
Las versiones históricas tienen instrucciones propias en su `README.md`.

## Versionado

Solo los cambios en el firmware justifican una nueva versión. Los cambios en las herramientas,
la documentación o el proceso de publicación no afectan la versión. [`.versionrc.json`](.versionrc.json)
define qué tipos de commit aparecen en el changelog.

`tools/version.sh` analiza los títulos de los commits desde el último tag de versión y determina
el incremento que corresponde. `make release` lo consulta antes de compilar y se detiene si no hay
cambios que justifiquen una nueva versión.

## Publicar un release

Desde `main`, con el árbol de trabajo limpio, Docker, Node.js/npm disponibles y `gh` autenticado, ejecutar:

```bash
make release
```

Este comando compila una vez, recopila las fuentes, actualiza `CHANGELOG.md` y usa la versión generada
para empaquetar las fuentes. Verifica los tres adjuntos antes de crear el commit y el tag, subirlos a `origin`
en un push atómico y publicar un GitHub Release con los adjuntos y las notas del changelog.
`make version` solo actualiza el changelog, sin crear un commit ni un tag.

- Si falla la preparación antes del commit, revisar `git status` y `git diff -- CHANGELOG.md`. Para empezar
  de nuevo, deshacer únicamente la entrada generada tras comprobar que no haya otros cambios.
- Una vez preparados, los tres adjuntos y `release-notes.md` quedan en `.build/releases/<tag>/`. Si falla
  el commit o el tag, revisar el estado local y completar solo el paso pendiente.
- Si falla el push, comprobar el remoto y reintentar el push atómico indicado. Si falla la publicación,
  usar el comando de reintento impreso por el script. Si el release ya existe, verificar los archivos
  publicados y subir solo los faltantes con `gh release upload <tag> <archivos>`. No volver a generar la
  versión ni recompilar para reintentar la publicación.

## Flashear el firmware

### Procedimiento de flasheo

1. Desconectar el cable USB y el cable TRRS que une ambas mitades del teclado.
2. Quitar la tapa del microcontrolador.
3. Entrar en modo bootloader:
   - Mantener presionado el botón de reset superior (el más cercano al conector USB)
   - Con el botón presionado, conectar ese lado del teclado a la PC
   - Soltar el botón
4. Flashear:
   - La PC detectará una nueva unidad de almacenamiento (RP2040)
   - Arrastrar el archivo `.uf2` dentro de esa unidad
   - El dispositivo se reiniciará automáticamente
5. Repetir el procedimiento para la otra mitad del teclado.
6. Conectar el cable TRRS entre ambas mitades y el USB a la PC.

## Usar con Vial

Una vez flasheado el firmware, se puede configurar el teclado usando [Vial](https://get.vial.today/):

1. Descargar e instalar Vial desde https://get.vial.today/
2. Conectar el teclado
3. Abrir Vial - debería detectar automáticamente el teclado
4. Configurar las capas y teclas según las preferencias

### Configurar Tab y AltGr con Tap Dance

Por defecto, el firmware solo asigna `Tab` a la tecla superior izquierda de la capa base. Para usar esa misma
tecla como `AltGr` al mantenerla presionada, se requiere una configuración manual en Vial:

1. En **Tap Dances**, seleccionar una entrada libre.
2. Asignar `Tab` a **On tap** y `Alt` derecho (`AltGr`) a **On hold**. Guardar con **Save**.
3. En **Keymap**, seleccionar la tecla `Tab` de la capa base y asignarle la entrada guardada desde **Tap Dance**.

Con la distribución **Español (Latinoamérica)**, para escribir `@` se mantiene presionada la tecla configurada
y se pulsa `Q`. Una pulsación breve sigue enviando `Tab`.

## Notas técnicas

- **Microcontrolador**: RP2040
- **Keymap**: Vial (4 capas dinámicas configurables)
- **Features**: OLED, RGB Matrix
- **Tapping term**: 180ms
- **Vial UID**: `{0x3B, 0x6B, 0xA0, 0x29, 0x80, 0x56, 0xED, 0xD1}`
- **Unlock combo**: Fila 0, columnas 0 y 1

## Licencia y código fuente

El firmware combinado para RP2040 (ARM) se distribuye bajo la [GNU GPL versión 3](LICENSE), sin garantía.
Los archivos que indican GPL versión 2 o posterior conservan esa opción. Para el binario se aplica la versión 3
porque incluye ChibiOS/RT, según las
[directrices de QMK para ARM](https://github.com/vial-kb/vial-qmk/blob/dd43959ae5c08d8a28d38a1acf7b04e86b14a344/docs/hardware_keyboard_guidelines.md#license).

Esta adaptación del teclado Corne se basa en [QMK](https://github.com/qmk/qmk_firmware) y
[Vial-QMK](https://github.com/vial-kb/vial-qmk). Se conservan los avisos de @foostan, Drashna Jaelre (@drashna)
y Elliot Powell (@e11i0t23). Las dependencias mantienen sus licencias y atribuciones respectivas.

En [Releases](https://github.com/DerivadaDX/corne-keyboard-firmware/releases), junto al UF2 de cada release
(incluidos `v2.1.0`, `v2.2.0`, `v2.3.0` y `v2.5.0`), descargar `corne-<versión>-source.zip` o
`corne-<versión>-source.tar.gz`. Ambos formatos contienen las mismas fuentes, dependencias, licencias e
instrucciones para verificar el SHA-256. Los archivos «Source code» generados por GitHub solo contienen el
repositorio de la etiqueta, sin las dependencias de compilación.
