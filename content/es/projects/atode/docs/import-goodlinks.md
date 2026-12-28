---
title: Importa desde GoodLinks
description: Copia tu biblioteca de GoodLinks con la línea de comandos.
group: Importar
order: 8
---
Necesitas una Mac con GoodLinks 4.1 o posterior y la
[línea de comandos de Atode](/es/projects/atode/download/#cli). GoodLinks
debe estar abierto y su API debe estar activada en los ajustes.

1. Primero cuenta. Esto no envía nada:

   ```sh
   atode import goodlinks --dry-run
   ```

2. Importa y después trae los enlaces a esta computadora:

   ```sh
   atode import goodlinks
   atode sync
   ```

La importación copia la dirección, el título, las fechas, la estrella, las
etiquetas, los resaltados y el texto de los artículos que GoodLinks tiene.
No cambia GoodLinks. Una biblioteca de 150,000 enlaces tarda entre 80 y 90
minutos.

Por ahora solo se puede importar desde GoodLinks. La
[guía completa](https://github.com/NakamaDevs/atode/blob/main/docs/cli.md#import-from-goodlinks), en inglés, tiene todas
las opciones.
