---
title: Instalar Atode en Chrome
description: Instala la extensión de prueba de Atode y fíjala en la barra de Chrome.
draft: true
---

Esta guía explica cómo instalar Atode 0.13.0 en Chrome para Windows durante la prueba cerrada. Al terminar, tendrás el icono de Atode visible en la barra de Chrome.

## 1. Descarga y descomprime la extensión

[Abre el repositorio de Atode en GitHub](https://github.com/NakamaDevs/atode). En **Releases**, busca la versión `chrome-extension-v0.13.0`. En **Assets**, selecciona `atode-chrome-extension-0.13.0.zip` para descargar la extensión.

Haz clic derecho en el ZIP y elige **Extraer todo**. Guárdalo en una carpeta que puedas conservar, porque Chrome carga la extensión desde allí.

## 2. Carga la carpeta en Chrome

1. Escribe `chrome://extensions` en la barra de direcciones y pulsa **Enter**.
2. Activa **Modo de desarrollador** en la esquina superior derecha.
3. Pulsa **Cargar extensión sin empaquetar**.
4. En la ventana que se abre, entra en la carpeta donde extrajiste Atode. Si solo ves `fonts` e `icons`, quédate ahí y pulsa **Seleccionar carpeta**. La ventana muestra solo carpetas.

![Pantalla Extensiones de Chrome con Modo de desarrollador arriba a la derecha y Cargar extensión sin empaquetar arriba a la izquierda](/atode/chrome-cargar-extension.png)

Comprueba que **Atode 0.13.0** aparezca en la lista con el interruptor activado. Si Chrome indica que falta el manifiesto, abre la carpeta extraída en el Explorador de archivos. Busca `manifest.json` y vuelve a seleccionar en Chrome la carpeta que lo contiene. Por ejemplo, si el archivo está en `C:\atode\manifest.json`, selecciona `C:\atode`.

## 3. Fija Atode en la barra

Pulsa **Extensiones**, el botón con forma de pieza de rompecabezas junto a la barra de direcciones. Busca **Atode** en la lista. Si su icono todavía no aparece en la barra, pulsa la chincheta a la derecha de su nombre.

![Menú Extensiones de Chrome con la chincheta a la derecha de Atode](/atode/chrome-menu-fijar-atode.png)

![Icono verde de Atode fijado a la izquierda del botón Extensiones de Chrome](/atode/chrome-atode-en-la-barra.png)

Cuando veas el icono de Atode en la barra, la instalación está lista. Para conectar la extensión y sincronizar tus enlaces, necesitas una cuenta activa de la prueba.

[Siguiente paso. Guarda tu primer enlace](/es/atode/primeros-pasos/)
