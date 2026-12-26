---
title: Run your own server
description: Start an Atode server with Docker.
group: Self-host
order: 9
---
You need Docker with Compose 2.23.1 or later, `curl`, and `openssl`. The
image is for amd64. Docker Desktop and OrbStack emulate it on a Mac with
Apple Silicon.

A passkey works only on the host name that made it. If you want a public
address, read the
[HTTPS step](https://github.com/NakamaDevs/atode/blob/main/docs/self-hosting.md#5-use-a-host-name-with-https) first.

1. Download the two files, and make the database password:

   ```sh
   mkdir atode && cd atode
   curl -fsSLO https://raw.githubusercontent.com/NakamaDevs/atode/main/deploy/selfhost/compose.yaml
   curl -fsSL -o .env https://raw.githubusercontent.com/NakamaDevs/atode/main/deploy/selfhost/.env.example
   chmod 600 .env
   echo "ATODE_DB_PASSWORD=$(openssl rand -hex 32)" >> .env
   ```

2. Start the server:

   ```sh
   docker compose up --detach
   ```

3. Make the first account. The
   [full guide](https://github.com/NakamaDevs/atode/blob/main/docs/self-hosting.md#3-make-the-first-account) has the
   command. It also covers HTTPS, backups, and updates.

You take care of your own server: its backups, its updates, and its
security.
