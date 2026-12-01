# Corne Keyboard Firmware

Este repositorio contiene la configuración y firmware QMK + Vial para el teclado Corne (crkbd) con microcontrolador
RP2040.

## Estructura del repositorio

- `crkbd/`: fuentes del teclado para Vial-QMK
  - `keymaps/vial/`: configuración del keymap Vial
  - `r2g/`: definición del hardware (keyboard.json, r2g.c)
- `build.sh`: script automatizado de compilación
- `qmk-environment.yml`: ambiente conda para QMK

## Requisitos previos

### Instalar dependencias del sistema

```bash
sudo apt install git make zsh rsync gcc-arm-none-eabi binutils-arm-none-eabi libnewlib-arm-none-eabi
```

Instala Conda (por ejemplo, mediante [Miniforge](https://github.com/conda-forge/miniforge)) y asegúrate de que el
comando `conda` esté disponible en el `PATH` antes de compilar.

### Clonar Vial-QMK

```bash
git clone https://github.com/vial-kb/vial-qmk.git ~/Desarrollo/vial-kb/vial-qmk
cd ~/Desarrollo/vial-kb/vial-qmk
make git-submodules
```

### Configurar QMK

Vuelve al directorio raíz de este repositorio (`corne-keyboard-firmware`) y ejecuta:

```bash
conda env create -f qmk-environment.yml
conda activate qmk
```

## Compilar el firmware

### Usando el script automatizado

```bash
make build
# o directamente:
./build.sh
```

El script `build.sh`:

1. Activa el ambiente conda `qmk`
2. Copia automáticamente las fuentes de `./crkbd` a `~/Desarrollo/vial-kb/vial-qmk/keyboards/crkbd`
3. Compila el firmware con `make crkbd/r2g:vial`
4. Mueve el archivo `.uf2` resultante a `./.build/`
5. Limpia y restaura el repositorio vial-qmk

## Publicar un release

Desde `main`, con el árbol de trabajo limpio, Node.js/npm disponibles, `gh` autenticado y una copia limpia de
Vial-QMK, ejecuta:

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
