---
title: Back up or delete your data
description: Make a backup, download everything, or close your account.
group: Privacy
order: 10
---
## Make a backup

- **macOS app:** turn on the backup in Settings. The app writes to iCloud
  Drive, or to a folder that you choose. It keeps the 7 newest backups.
- **Command line:** run `atode backup <folder>`. To put a backup back into
  your account, run `atode restore <backup folder>`.

A backup is JSON and Markdown files.

## Download everything

Open `/delete-account` on your server and select "Make a backup". You get one
ZIP file with your account data, your links, and the text of your articles.

## Delete your account

The same page deletes the account. You must sign in again and enter the name
of the account. You cannot undo this. Copies stay in the backups of the
server for some time.

The [privacy page](/projects/atode/privacy/) says what Atode keeps.
