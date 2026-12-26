---
title: Atode and your privacy
description: What each Atode app stores, where it is, and what the server keeps.
draft: true
# Open, for the owners: which text is the main one (this page or the policy
# on the server), and the legal name and contact address.
---
This page is a draft. The owners approve the final text. The policy that is
in force is at
[atode.nakamadevs.com/privacy](https://atode.nakamadevs.com/privacy). If the
two texts differ, that policy is correct.

It covers the Atode apps and our server at `atode.nakamadevs.com`. If you use
the server of another person, ask that person.

## In short

- Atode does not sell your data. It has no ads, no analytics, and no
  tracking.
- Atode does not read your browsing history or the pages that you save.
- Atode uses your data only to run the service.

## What the server keeps

| Data | How long |
|---|---|
| Your account: a random ID, a display name or GitHub login, and your public passkeys | Until you delete the account. You can remove a passkey earlier |
| A recovery email address, only if you add one | Until you remove it |
| Your links: address, title, tags, state, times, and the device that saved them | Until you delete the account |
| Your notes, your highlights, and the data of an import | As the links |
| The text of an article, only from a GoodLinks import or a backup that you restore | Until you delete the link |
| Your devices: name, kind, a random ID, and the times of sign-in and last use | Until you sign the device out, and then 30 days |

When you delete a link, the server keeps a record of it, so your other
devices delete it too. That record stays until you delete the account.

The server uses your network address (IP address) for its limits. It writes
the address to its log only when a limit or a bot check stops a request.

The web app uses cookies only for the sign-in.

## What each app keeps on your device

| App | Data |
|---|---|
| Chrome extension | The saves that wait, a copy of the 50 newest links or fewer, your options, a random ID, and the sign-in |
| Desktop app and command line | A copy of your links, and the sign-in in the keyring of the system |
| Mobile app | A copy of your links, and the sign-in in the protected store of the system |
| MCP server and Alfred | They use the command line and its copy |

The Chrome extension asks for the `tabs` permission. Chrome describes it as
"Read your browsing history". The extension reads the address and the title
of a tab only when you save it. It also looks for an open Atode tab when you
open Atode, and sends nothing of that.

The apps send your links only to the server that you sign in to.

## Who else gets data

| Company | Why |
|---|---|
| exe.dev | It hosts the server, the database, and the backups |
| GitHub | It signs you in, only if you choose GitHub |
| Cloudflare | It sends the recovery email, only if you add an address |

## Your choices

- Download all your data at
  [atode.nakamadevs.com/delete-account](https://atode.nakamadevs.com/delete-account).
- Delete your account and its data on the same page.

Deleted data normally stays in the backups of the server for about 28 to 30
days, and longer if a nightly backup fails.
