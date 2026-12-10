# Corne Keyboard Firmware

Este repositorio contiene la configuración y firmware QMK + Vial para el teclado Corne (crkbd) con microcontrolador
RP2040.

## Estructura del repositorio

- `crkbd/`: fuentes del teclado para Vial-QMK
  - `keymaps/vial/`: configuración del keymap Vial
  - `r2g/`: definición del hardware (keyboard.json, r2g.c)
- `Dockerfile`: imagen de compilación con QMK CLI, toolchain ARM y Vial-QMK
- `build.sh`: script de compilación dentro de la imagen

## Requisitos previos

- `git` y `make`
- Docker (funciona en modo rootless; no requiere `sudo`)

La compilación no necesita Python, conda, toolchain ARM ni una copia local de Vial-QMK: todo eso está en la imagen.

## Compilar el firmware

```bash
make build
```

Si la imagen no existe, `make build` la crea primero con `make image`. Esa primera vez descarga la imagen base
`ghcr.io/qmk/qmk_cli` y clona Vial-QMK con sus submódulos, por lo que tarda varios minutos y ocupa algunos GB.
Las compilaciones siguientes reutilizan la imagen.

En cada compilación, un contenedor descartable:

1. Monta `./crkbd` en solo lectura y `./.build` como salida
2. Copia las fuentes a `keyboards/crkbd` dentro del árbol de Vial-QMK de la imagen
3. Compila el firmware con `make crkbd/r2g:vial`
4. Deja el archivo resultante en `.build/crkbd_r2g_vial.uf2`

## Actualizar Vial-QMK

La versión de Vial-QMK está fijada por commit en la variable `VIAL_QMK_REF` del `Makefile`, y la imagen se etiqueta
como `corne-firmware-builder:<primeros 12 caracteres del commit>`. Para probar otra versión:

```bash
make build VIAL_QMK_REF=<commit>
```

Si funciona, actualiza el valor por defecto de `VIAL_QMK_REF` en el `Makefile` y haz commit del cambio. Las imágenes
de versiones anteriores pueden borrarse con `docker image rm corne-firmware-builder:<tag>`.

## Publicar un release

Desde `main`, con el árbol de trabajo limpio, Docker, Node.js/npm disponibles y `gh` autenticado, ejecuta:

```bash
make release
```

Este comando compila el firmware, actualiza `CHANGELOG.md`, crea el commit y el tag de versión, los sube a
`origin` en un push atómico y publica un GitHub Release con las notas del changelog y el archivo
`.build/crkbd_r2g_vial.uf2` adjunto. `make version` solo actualiza el changelog, sin crear un commit ni un tag.

Si falla la publicación después del push, sigue el comando de reintento que imprime el script en lugar de
volver a ejecutar `make release`.

## Flashear el firmware

### Procedimiento de flasheo

1. **Desconectar** el cable USB y el cable TRRS que une ambas mitades del teclado.

2. **Quitar la tapa** del microcontrolador.

3. **Entrar en modo bootloader**:

   - Mantener presionado el botón de reset superior (el más cercano al conector USB)
   - Mientras mantiene el botón presionado, conectar ese lado del teclado a la PC
   - Soltar el botón

4. **Flashear**:

   - La PC detectará una nueva unidad de almacenamiento (RP2040)
   - Arrastrar el archivo `.uf2` dentro de esa unidad
   - El dispositivo se reiniciará automáticamente

5. **Repetir** el procedimiento para la otra mitad del teclado.

6. **Conectar** el cable TRRS entre ambas mitades y el USB a la PC.

## Usar con Vial

Una vez flasheado el firmware, puede configurar el teclado usando [Vial](https://get.vial.today/):

1. Descargar e instalar Vial desde https://get.vial.today/
2. Conectar el teclado
3. Abrir Vial - debería detectar automáticamente el teclado
4. Configurar las capas y teclas según sus preferencias

## Notas técnicas

- **Microcontrolador**: RP2040
- **Keymap**: Vial (4 capas dinámicas configurables)
- **Features**: OLED, RGB Matrix
- **Tapping term**: 180ms
- **Vial UID**: `{0x3B, 0x6B, 0xA0, 0x29, 0x80, 0x56, 0xED, 0xD1}`
- **Unlock combo**: Fila 0, columnas 0 y 1
