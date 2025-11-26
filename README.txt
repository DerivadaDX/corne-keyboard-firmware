Si se quiere realizar algun cambio sobre la configuración actual, reemplazar la carpeta 
"(ruta de instalación de qmk_msys)  \qmk_firmware\keyboards\crkbd" por la carpeta "crkbd" del drive y realizar los cambios en 
la nueva carpeta, luego, en msys ejecutar el comando "qmk compile -kb crkbd/r2g -km default -e CONVERT_TO=elite_pi" el nuevo .uf2 se encontrará en 
"\qmk_firmware".

Para flashear el nuevo firmware: 
1. Desconectar el teclado y cable que une ambos teclados
2. Presionar el botón de reset que se encuentra en el orificio debajo de la pantalla (con un alfiler o similar) y conectar el teclado con el reset presionado.
3. Deberá ahora tener acceso a la carpeta con la memoria interna del rp2040, arrastre el archivo .uf2 a esta carpeta y se reiniciará automáticamente.
4. repetir para la otra parte del teclado.
  