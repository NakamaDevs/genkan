---
title: Install Atode in Chrome
description: Install the beta of the Atode extension and pin it to the Chrome toolbar.
draft: true
---

This guide covers Atode 0.13.0 in Chrome for Windows during the closed beta. The screenshots show Chrome in Spanish.

## 1. Download and extract the extension

[Open the Atode repository on GitHub](https://github.com/NakamaDevs/atode). Under **Releases**, find `chrome-extension-v0.13.0`. Under **Assets**, select `atode-chrome-extension-0.13.0.zip` to download the extension.

Right-click `atode-chrome-extension-0.13.0.zip` and choose **Extract all**. Keep the extracted folder in place, because Chrome loads the extension from that location.

## 2. Load the folder in Chrome

1. Enter `chrome://extensions` in the address bar.
2. Turn on **Developer mode** in the upper-right corner.
3. Select **Load unpacked**.
4. In the window that opens, go to the folder where you extracted Atode. If you see only `fonts` and `icons`, stay there and click **Select Folder**. This window only shows folders.

![Chrome Extensions with Developer mode and Load unpacked visible](/atode/chrome-cargar-extension.png)

Check that **Atode 0.13.0** appears in the list and is switched on. If Chrome reports a missing manifest, open the extracted folder in File Explorer. Find `manifest.json`, then select its containing folder in Chrome. For example, if the file is `C:\atode\manifest.json`, select `C:\atode`.

## 3. Pin Atode to the toolbar

Open **Extensions** using the puzzle-piece button near the address bar. Find **Atode** in the list. If its icon is missing from the toolbar, click the pin to the right of its name.

![Chrome Extensions menu with the pin to the right of Atode](/atode/chrome-menu-fijar-atode.png)

![The green Atode icon pinned just to the left of the Extensions button](/atode/chrome-atode-en-la-barra.png)

The icon confirms that Atode is installed. You need an active beta account to connect the extension and sync your links.

[Next step. Save your first link](/atode/primeros-pasos/)
