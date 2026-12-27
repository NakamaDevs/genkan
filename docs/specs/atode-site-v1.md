# Atode product site v1 spec (NAK-1479)

Status: built, not public. The owner accepts a local preview first. The
privacy page and the terms are drafts.

## Goal

A person who does not know Atode opens `https://nakamadevs.com/projects/atode/`
and sees what Atode is, how it looks, where it runs, and how to start. The
site for contributors stays at `https://nakamadevs.github.io/atode/`, in the
Atode repository.

The structure follows the product pages of `superlogical.com`. The words and
the design are our own. The company site and its rules are in
[site-v1.md](site-v1.md).

## Pages

Each page is also below `/es/`. Each page has the product menu, and a closing
part with links to the repository and to the contributor site.

| Address | Page | Source in `content/projects/atode/` |
|---|---|---|
| `/projects/atode/` | The product home: the headline, one picture, and the features | `index.md`, `_features/` |
| `/projects/atode/download/` | Each platform with its status, and its requirement when a version exists | `download.md`, `_platforms/` |
| `/projects/atode/demo/` | The demo. In Spanish, a page that opens it. With no pin, a note that it comes soon | The pin, `demo.md` |
| `/projects/atode/docs/` | The user guide: links in groups, with the same groups at the side | `docs/index.md` |
| `/projects/atode/docs/<slug>/` | One guide, with the groups at the side | `docs/<slug>.md` |
| `/projects/atode/changelog/` | Each release, the newest first | `changelog/index.md` |
| `/projects/atode/changelog/<platform>/` | The releases of one platform | `changelog/<date>-<platform>-<version>.md` |
| `/projects/atode/privacy/` | The privacy page of the product | `privacy.md` |
| `/projects/atode/terms/` | The terms of the hosted service | `terms.md` |

A product has such a site when `content/projects/<slug>/index.md` exists. A
product with only `projects/<slug>.md` has one simple page.

## Design

- **Facts.** They come from `NakamaDevs/atode` at commit
  `0812a7fc8786ab3024147a61b0515a69a5dbfee1` (2026-12-26): the README, the
  guides in `docs/`, the CHANGELOG files, and the privacy files.
- **Pictures.** The site shows only the UI with the new navigation (Atode
  #133). The files in `web/projects/atode/` are captures of the real web app
  with sample links, from an offline build of the demo of Atode #147 at
  commit `d036c90e`. The notice of the demo, its save form, and its row
  buttons were hidden for the capture. The picture follows the colors of the
  system or of the color switch. The new navigation is in the web app 0.8.0.
  The server of NakamaDevs does not use that version yet, and the page says
  so.
- **Missing pictures.** A file names a picture that it needs in `wanted`.
  The build lists it as an open item. A draft page shows a note, and a
  release page shows nothing.
- **Status of a platform.** `available`, `beta`, `soon`, or `planned`. A
  build that needs a manual step to open, or that no store has, is `beta`.
- **Drawings of the platforms.** They are our own, in the color of the text.
  They show a kind of device, not the logo of another company.
- **Changelog.** The entries are short texts for users, in two languages,
  written from the CHANGELOG files. The files of Atode are for developers
  and in English only, so a direct copy does not fit. The page links to
  them. `mise run atode:releases -- <folder>` compares the entries with an
  Atode checkout. It fails when a version or a date is wrong, and lists
  the newer releases that the site does not have.
- **Platform filter.** Each platform has its own page, so the filter is a
  row of links. It needs no script.

### The demo

Atode #147 makes the demo: the web app with sample data, no server, and no
account, as a ZIP of a release with a SHA-256 value.

- **Pin.** `pins/atode-demo.yaml` holds `version`, `url`, and `sha256`.
  Three empty values mean that no demo exists. A file with only some of the
  values stops the build. The address must be a release
  file of `NakamaDevs/atode`.
- **Fetch.** `mise run site:build` and `site:build:release` read the pin.
  `scripts/fetch_demo.py` (Python standard library) downloads the ZIP,
  compares its SHA-256 with the pin, and unpacks it into `build/demo/`. A
  ZIP that is already there with the correct SHA-256 is used again. A wrong
  SHA-256, an unsafe path, a link, a ZIP larger than 50 MB, or a ZIP with no
  `index.html` stops the build.
- **Place.** The files go to `/projects/atode/demo/`, the address that Atode
  GH147-AC4a tests. The demo has the full window, with no menu of this site.
  It is in English only, so `/es/projects/atode/demo/` is a page that says so
  and has a button that opens the demo. No page uses an iframe.
- **Script rule.** SITE-AC10 stays for every page that this repository
  makes. Only the demo can load other scripts, and only from the same host.
  The build stops when an HTML or CSS file of the demo names a file of
  another host. The build cannot see a call that a script makes at run time.
  The Content Security Policy of the demo blocks such a call
  (`connect-src 'none'`), and `tool/demo/check.mjs` looks for one.
- **With an empty pin**, the page shows the pictures and says that the
  demo comes soon. The home page then offers the guide as its second button,
  not the demo.

To change the demo: put the three values in the pin, run
`mise run site:build` and `mise run site:serve`, and then
`node tool/demo/check.mjs http://127.0.0.1:8788`. The check uses Google Chrome
on this machine. It is not a part of `mise run verify`.

## Acceptance criteria

| ID | Criterion | Proof |
|---|---|---|
| ATODE-AC1 | The build writes each page of the table above, in English and in Spanish. | `product_test.dart` |
| ATODE-AC2 | The home page has one `h1`, the lead, a Download button, the statement, and the pictures of a computer and a phone in light and dark colors. | `product_test.dart` |
| ATODE-AC3 | Each feature has a headline and a text. It has a picture, a code block, or an open item that names the missing picture. A release page shows no note for it. | `product_test.dart` |
| ATODE-AC4 | The download page shows each platform with its status. A platform that has a version shows its requirement. An unknown status, or a missing requirement, stops the build. | `product_test.dart` |
| ATODE-AC5 | The guide shows its pages in groups with a description for each one. Each page of the guide, the first one included, has the groups at the side and marks itself. A guide page also lists its own headings there, and each link goes to a heading of that page. | `product_test.dart` |
| ATODE-AC6 | The changelog shows each release with its platform, version, and date, the newest first. Each platform has a page with only its releases. A wrong file name stops the build. | `product_test.dart` |
| ATODE-AC7 | Each product page has the product menu: the icon with the name, Download, Demo, Docs, Changelog, and the repository, with `aria-current`. The page also links to the contributor site, the product privacy page, and the product terms. | `product_test.dart` |
| ATODE-AC8 | The privacy page and the terms are drafts, and each one is an open item. The privacy page links to the policy that is in force. | `product_test.dart` |
| ATODE-AC9 | With an empty pin, the demo page says that the demo comes soon, and the home page does not offer the demo. | `product_test.dart` |
| ATODE-AC10 | With a demo, it is at `/projects/atode/demo/`. The home page links to it. The Spanish demo page says that the demo is in English, and opens it. Every other page keeps SITE-AC10. | `product_test.dart` |
| ATODE-AC11 | A pin with some values, a wrong address, or a wrong SHA-256 stops the build. | `demo_test.dart` |
| ATODE-AC12 | A ZIP with a wrong SHA-256, an unsafe path, or no `index.html` is refused, and nothing is unpacked. | `demo_test.dart` |
| ATODE-AC13 | A demo with an HTML or CSS file that names another host stops the build. | `demo_test.dart` |
| ATODE-AC14 | The release check finds a wrong date, an unknown version, and a missing newer release. | `releases_test.dart` |
| ATODE-AC15 | The features are panels of three different widths, and each row is full: the first feature has a full row, a feature with code has a third, and another feature with a picture has a half. | `product_test.dart` |
| ATODE-AC16 | The download page has the platforms in groups. Each group is a row with a label and two or three panels of equal width. Each panel has a drawing, the status, and the requirement, or the text that no version exists. A missing `group` or an unknown `icon` stops the build. | `product_test.dart` |
| ATODE-AC17 | The download page and the guide end with the links only. They have no second Download button, because the reader is already there. | `product_test.dart` |
| ATODE-AC18 | In a browser, the demo sends each request to the host of the site and shows the new navigation. A saved link, a read link, and an archived link stay after a reload. | `tool/demo/check.mjs` |

SITE-AC10, SITE-AC33, and SITE-AC34 also cover these pages.

## Open items

1. **Demo.** It has no link back to this site, and it follows the colors of
   the system, not the color switch of this site. A change needs a new Atode
   release.
2. **Pictures of the new UI.** These do not exist: the extension popup, the
   desktop app, and the mobile app. The phone picture is the web app in a
   phone browser. Atode #134, #135, and #136 change the other apps.
3. **New navigation.** The web app 0.8.0 has it, but the server of NakamaDevs
   does not use that version yet. The pictures show it before a user of that
   server can have it.
4. **Privacy.** The page is a draft of the agent, not legal advice. The
   policy in force is `https://atode.nakamadevs.com/privacy`. The owner
   decides which of the two is the main one. Its contact address differs
   from the address of this site.
5. **Terms.** The draft has no legal name, address, applicable law,
   liability rule, rule for acceptable use, or rule for the end of the
   service.

## Risks

- **The facts can become old.** Only the changelog has a check against the
  Atode repository.
- **The demo runs scripts on the host of the company site.** It can read the
  `localStorage` of `nakamadevs.com`. That holds only the color selection.
