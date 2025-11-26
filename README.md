# Corne Keyboard Firmware (RP2040 / Elite Pi)

Este repositorio contiene la configuración y firmware para el teclado Corne (crkbd) con RP2040 (Elite Pi).

## Estructura del repositorio

- `crkbd/`: fuentes para QMK (copia en `qmk_firmware/keyboards/crkbd`).
- `firmware/`: artefactos compilados (`.uf2`, `.hex`).
- `docs/`: documentación adicional (ver `docs/flash.md`).
- `scripts/`: utilidades (ver `scripts/build.sh`).

## Compilar firmware

- **Ubicar fuentes**: La carpeta de fuentes se encuentra en `./crkbd`. Copie `./crkbd` a su instalación de QMK en `qmk_firmware/keyboards/crkbd` (o use `scripts/build.sh` que lo copia automáticamente).
- **Comando de compilación**:
  ```bash
  qmk compile -kb crkbd/r2g -km default -e CONVERT_TO=elite_pi
  ```
- **Artefacto**: Copie el `.uf2` resultante a `firmware/` (o use `scripts/build.sh` que lo copia automáticamente).

## Flashear el firmware

1. Desconectar el teclado y el cable que une ambas mitades.
2. Mantener presionado el botón de reset (orificio bajo la pantalla) y conectar el teclado mientras se mantiene
   presionado.
3. Aparecerá una unidad de almacenamiento del RP2040. Arrastrar el archivo `.uf2` a esa unidad; el teclado se reiniciará
   automáticamente.
4. Repetir el procedimiento para la otra mitad del teclado.

## Archivo compilado incluido

- `firmware/crkbd_r2g_default_elite_pi.uf2`: build precompilado listo para flashear en cada mitad.

## Notas

- Asegúrese de usar una versión reciente de QMK.
- Si utiliza QMK MSYS en Windows, la ruta puede ser similar a `C:\\qmk_msys\\qmk_firmware`.
