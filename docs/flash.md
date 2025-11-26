# Flasheo del firmware en RP2040 (Elite Pi)

1. Desconecte el teclado y el cable que une ambas mitades.
2. Mantenga presionado el botón de reset (orificio bajo la pantalla) y conecte el teclado mientras lo mantiene presionado.
3. Aparecerá una unidad de almacenamiento del RP2040. Arrastre el archivo `.uf2` (por ejemplo `firmware/crkbd_r2g_default_elite_pi.uf2`) a esa unidad; el teclado se reiniciará automáticamente.
4. Repita el procedimiento para la otra mitad del teclado.

Notas:
- Use una versión reciente de QMK.
- En Windows/QMK MSYS, la raíz suele ser `C:\qmk_msys\qmk_firmware`.
