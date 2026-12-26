---
title: Ten tu propio servidor
description: Inicia un servidor de Atode con Docker.
group: Servidor propio
order: 9
---
Necesitas Docker con Compose 2.23.1 o posterior, `curl` y `openssl`. La
imagen es para amd64. Docker Desktop y OrbStack la emulan en una Mac con
Apple Silicon.

Una llave de acceso solo funciona en el nombre de host que la creó. Si
quieres una dirección pública, lee antes el
[paso de HTTPS](https://github.com/NakamaDevs/atode/blob/main/docs/self-hosting.md#5-use-a-host-name-with-https), en
inglés.

1. Descarga los dos archivos y crea la contraseña de la base de datos:

   ```sh
   mkdir atode && cd atode
   curl -fsSLO https://raw.githubusercontent.com/NakamaDevs/atode/main/deploy/selfhost/compose.yaml
   curl -fsSL -o .env https://raw.githubusercontent.com/NakamaDevs/atode/main/deploy/selfhost/.env.example
   chmod 600 .env
   echo "ATODE_DB_PASSWORD=$(openssl rand -hex 32)" >> .env
   ```

2. Inicia el servidor:

   ```sh
   docker compose up --detach
   ```

3. Crea la primera cuenta. La
   [guía completa](https://github.com/NakamaDevs/atode/blob/main/docs/self-hosting.md#3-make-the-first-account), en
   inglés, tiene el comando. También explica HTTPS, las copias de seguridad
   y las actualizaciones.

Tú cuidas tu propio servidor: sus copias, sus actualizaciones y su
seguridad.
