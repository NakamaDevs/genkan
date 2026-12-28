---
title: Atode y tu privacidad
description: Qué guarda cada app de Atode, dónde está y qué conserva el servidor.
draft: true
# Pendiente, para los dueños: qué texto es el principal (esta página o la
# política del servidor), y el nombre legal y la dirección de contacto.
---
Esta página es un borrador. Los dueños aprueban el texto final. La política
vigente está en
[atode.nakamadevs.com/privacy](https://atode.nakamadevs.com/privacy), en
inglés. Si los dos textos difieren, vale esa política.

Cubre las apps de Atode y nuestro servidor en `atode.nakamadevs.com`. Si usas
el servidor de otra persona, pregúntale a esa persona.

## En resumen

- Atode no vende tus datos. No tiene anuncios, analítica ni rastreo.
- Atode no lee tu historial de navegación ni las páginas que guardas.
- Atode usa tus datos solo para dar el servicio.

## Qué conserva el servidor

| Datos | Cuánto tiempo |
|---|---|
| Tu cuenta: un ID aleatorio, un nombre visible o tu usuario de GitHub, y tus llaves de acceso públicas | Hasta que borras la cuenta. Puedes quitar una llave antes |
| Un correo de recuperación, solo si lo agregas | Hasta que lo quitas |
| Tus enlaces: dirección, título, etiquetas, estado, fechas y el dispositivo que los guardó | Hasta que borras la cuenta |
| Tus notas, tus resaltados y los datos de una importación | Igual que los enlaces |
| El texto de un artículo, solo de una importación de GoodLinks o de una copia que restauras | Hasta que borras el enlace |
| Tus dispositivos: nombre, tipo, un ID aleatorio y las fechas de acceso y último uso | Hasta que cierras la sesión del dispositivo, y 30 días más |

Cuando borras un enlace, el servidor conserva un registro de él para que tus
otros dispositivos también lo borren. Ese registro queda hasta que borras la
cuenta.

El servidor usa tu dirección de red (dirección IP) para sus límites. La
escribe en su registro solo cuando un límite o un control de bots detiene
una petición.

La app web usa cookies solo para el acceso.

## Qué guarda cada app en tu dispositivo

| App | Datos |
|---|---|
| Extensión de Chrome | Los enlaces que esperan, una copia de los 50 enlaces más nuevos o menos, tus opciones, un ID aleatorio y el acceso |
| App de escritorio y línea de comandos | Una copia de tus enlaces, y el acceso en el llavero del sistema |
| App móvil | Una copia de tus enlaces, y el acceso en el almacén protegido del sistema |
| Servidor MCP y Alfred | Usan la línea de comandos y su copia |

La extensión de Chrome pide el permiso `tabs`. Chrome lo describe como leer
tu historial de navegación. La extensión lee la dirección y el título de una
pestaña solo cuando la guardas. También busca una pestaña abierta de Atode
cuando abres Atode, y no envía nada de eso.

Las apps envían tus enlaces solo al servidor en el que entras.

## Quién más recibe datos

| Empresa | Para qué |
|---|---|
| exe.dev | Aloja el servidor, la base de datos y las copias |
| GitHub | Te da acceso, solo si eliges GitHub |
| Cloudflare | Envía el correo de recuperación, solo si agregas una dirección |

## Tus opciones

- Descarga todos tus datos en
  [atode.nakamadevs.com/delete-account](https://atode.nakamadevs.com/delete-account).
- Borra tu cuenta y sus datos en la misma página.

Los datos borrados quedan normalmente en las copias del servidor entre 28 y
30 días, y más si falla una copia nocturna.
