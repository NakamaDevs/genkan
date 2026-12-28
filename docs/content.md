# Content guide

All words and links of the site are Markdown files in `content/`. This page
says what each file does and which metadata it can have.

## The form of a file

A file starts with metadata between two `---` lines. The metadata is YAML:
one `key: value` on each line. The text below it is Markdown.

```markdown
---
title: About us
description: Who we are and how we work.
nav: About
---
The text of the page, in **Markdown**.
```

The build stops with the name of the file when a key is unknown, a necessary
key is missing, or a value has the wrong form. A YAML value that holds `: `
needs quotation marks.

## What the folders do

| Path | What it makes | Address |
|---|---|---|
| `index.md` | The home page | `/` |
| `404.md` | The page for an address that does not exist | `/404.html` |
| `vision.md` | The page with the plan, the team, and the community part | `/vision/` |
| `_services/` | The beliefs on the home page. `index.md` is the title. Each other file is one row. | `/#services` |
| `_projects/` | The projects on the home page and on the projects page. `index.md` is the title. Each other file is one card. | `/#projects`, `/projects/` |
| `projects/index.md` | The heading and the text of the projects page | `/projects/` |
| `_team/` | The team, on the vision page. The home page shows only the names. | `/vision/#team` |
| `_announcement/index.md` | The product announcement of the home page. The file is optional. | `/#announcement` |
| `_contact/index.md` | The contact part of the home page | `/#contact` |
| `_community/index.md` | The community part of the vision page. The file is optional. | `/vision/#community` |
| `updates/index.md` | The list of the articles | `/updates/` |
| `updates/<date>-<slug>.md` | One article | `/updates/<slug>/` |
| `projects/<slug>.md` | One page for the product `_projects/<slug>.md` | `/projects/<slug>/` |
| `projects/<slug>/` | A site for the product, when the folder has an `index.md` | `/projects/<slug>/` and below |
| `about.md` or `about/index.md` | A page of its own | `/about/` |
| `legal/privacy.md` | A page of its own, in a folder | `/legal/privacy/` |

A folder name that starts with `_` is a part of a page. The site knows
only the six parts above, and the two parts of [a product site](#a-product-site). A page path can hold `a` to `z`, `0` to `9`, and
`-`.

## Languages

The files directly in `content/` are the English site, at `/`. The folder
`content/es/` holds the same structure in Spanish, and makes the pages below
`/es/`.

- Give each file of `content/` a file with the same name in `content/es/`.
  The build stops when a necessary file is missing.
- A value that is not a text, such as `photo`, `url`, `address`, or `order`,
  must be the same in the two files.
- A page of its own can exist in one language only. Its language link then
  goes to the home page of the other language.
- The words of the page itself, such as "See our projects", are not in
  `content/`. They are in `_Words` in `lib/src/site.dart`.

## Metadata for each file

Every file can have `draft: true`. See [Drafts](#drafts-and-open-items).

### `index.md`

| Key | Necessary | Use |
|---|---|---|
| `title` | Yes | The title of the browser tab |
| `description` | Yes | The text for search engines and link previews |
| `headline` | Yes | The large heading |
| `statement` | Yes | One sentence in a panel of its own |
| `links` | No | The links of the footer: `Label: address` lines, shown in this order. An address starts with `https://`, or is the path of a page of the same language, such as `/privacy/` or `/es/privacy/`. |

The text below the metadata is the lead under the heading.

### `404.md`

| Key | Necessary | Use |
|---|---|---|
| `title` | Yes | The heading of the page |

### `index.md` of `_services/`, `_projects/`, and `_team/`

| Key | Necessary | Use |
|---|---|---|
| `title` | Yes | The heading of the part |

### A card

Every card can have `order`, a whole number. The cards show from the lowest
number to the highest. Cards with the same number show by file name.

| Folder | Key | Necessary | Use |
|---|---|---|---|
| `_services/` | `title` | Yes | The name of the service |
| `_projects/` | `title` | Yes | The name of the product |
| `_projects/` | `kind` | Yes | The label on the card, such as `App` |
| `_projects/` | `icon` | Yes | A square picture below `web/`, such as `projects/icons/atode.svg`. The card shows it when the product has no site. |
| `_projects/` | `url` | Yes | The repository of the product. It must start with `https://`. The card links to it only when the product has no page in `projects/`. |
| `_team/` | `name` | Yes | The name of the person |
| `_team/` | `role` | No | The role, in a few words |
| `_team/` | `photo` | No | A file below `web/`, such as `team/kei.jpg` |
| `_team/` | `links` | No | `Label: address` lines. Each address must start with `https://`. |

The text below the metadata is the text of the card. For a person, it is the
bio, and a release needs it.

### `_contact/index.md`

| Key | Necessary | Use |
|---|---|---|
| `title` | Yes | The heading of the part |
| `nav` | Yes | The label of the button in the menu |
| `button` | Yes | The label of the large button |
| `address` | No | Where the button goes. It must start with `mailto:` or `https://`. |

### `_announcement/index.md`

| Key | Necessary | Use |
|---|---|---|
| `label` | Yes | The short text above the title, such as `Our product` |
| `title` | Yes | The heading of the part |
| `product` | Yes | The name of a file in `_projects/`, without `.md` |
| `button` | Yes | The label of the button of the part, which goes to the product |

The text below the metadata shows under the heading. Remove the file to
remove the part. The hero then gets a button to the projects.

### An article in `updates/`

Name the file `<date>-<slug>.md`, such as `2026-01-31-a-title.md`. The slug
makes the address. Use the same file name in `content/es/updates/`.

| Key | Necessary | Use |
|---|---|---|
| `title` | Yes | The heading of the article |
| `author` | Yes | Who wrote it. Do not use the name of a person who did not write or approve the text. |
| `date` | Yes | The date in the file name, such as `2026-01-31` |
| `cover`, `cover_alt` | Yes | A 16:9 picture below `web/`, and its text for a reader who cannot see it. The list and the article show it. |
| `description` | No | The text in the list, for search engines, and for link previews |

The list shows the newest article first. Each article links to the one
before it. `updates/index.md` has the metadata of
[a page of its own](#a-page-of-its-own).

### `_community/index.md`

| Key | Necessary | Use |
|---|---|---|
| `title` | Yes | The heading of the part |
| `button` | Yes | The label of the button |
| `image` | Yes | A file below `web/`, such as `community.jpg`. A 16:9 image fits. |
| `address` | No | Where the button goes. It must start with `https://`. |

The text below the metadata shows under the heading. Remove the file to
remove the part.

### A product site

The folder `projects/<slug>/` holds these files. All of them are necessary,
except the files in the folders with many files. The build stops for a file
that it does not know.

| File | Keys | Text |
|---|---|---|
| `index.md` | `title`, `description`, `headline`, `closing` (the heading at the end of each page), `contributors` (an address), `statement` (a text in a panel of its own), `mark` (optional, a short sign that shows very large behind it), `image`, `image_dark`, `alt`, `phone`, `phone_dark`, `phone_alt` (the same UI on a phone), `caption`, `wanted` | The lead |
| `_features/<name>.md` | `title`, `order`, `image` with `alt` and `image_dark`, or `code`, `demo`, and `wanted` | The text of the feature |
| `download.md`, `demo.md`, `privacy.md`, `terms.md`, `docs/index.md`, `changelog/index.md` | As [a page of its own](#a-page-of-its-own) | The text of the page |
| `_platforms/<name>.md` | `title`, `order`, `group` (the label of the row, with two or three platforms), `icon` (`puzzle`, `browser`, `laptop`, `desktop`, `phone`, `terminal`, `keyboard`, or `server`), `status` (`available`, `beta`, `soon`, or `planned`), `requirement` (necessary for `available` and `beta`), `links` | What the reader must know |
| `docs/<slug>.md` | `title`, `description`, `group`, `order` | One guide page |
| `changelog/<date>-<platform>-<version>.md` | `title`, the name of the platform for a reader | The changes. Start a correction with `**Fix:**`, or `**Corrección:**` in Spanish. |

The first feature gets a full row. A feature with `code` gets a third of a row,
and another feature with a picture gets a half. Set `order` so that each row is
full. A test checks this.

`wanted` names a picture that does not exist yet. The build lists it as an
open item. `image_dark` shows with the dark colors.

`demo` is the view of the live demo that opens in place of the picture, such
as `"#sessions"` or `"?state=unread"`. Write it in quotation marks: YAML reads
`#` as a comment. It needs an `image`, which stays when the demo cannot show.

A link in the text needs the full path, such as
`/projects/atode/download/`, or `/es/projects/atode/download/` in Spanish.

After a release of Atode, add its changelog entry in the two languages. Then
run `mise run atode:releases -- <folder of an Atode checkout>`.

### A page of its own

`vision.md`, `projects/index.md`, and `updates/index.md` have the same metadata.
They are always in the menu, in the order Projects, Vision, Updates. Without
`nav`, the menu shows their `title`.

| Key | Necessary | Use |
|---|---|---|
| `title` | Yes | The heading of the page and the title of the browser tab |
| `description` | No | The text for search engines and link previews |
| `nav` | No | The label of a link in the menu. Without it, the menu has no link to the page. |
| `order` | No | The position among the pages in the menu |

## Drafts and open items

`draft: true` says that the text of the file is not final. Remove the line
when the text is final.

`mise run site:build` makes a draft site. Every page has a draft banner and
asks search engines not to list it. The command prints each open item:

- each file with `draft: true`;
- each picture that a product site names in `wanted`;
- a product site with an empty demo pin in `pins/`;
- a person with no `role`, no `photo`, or no bio;
- the contact part with no `address`;
- the community part with no `address`.

`mise run site:build:release` makes the public site. It prints the same
open items, and it always builds. An open item never stops a build. The
owner asked for this on 2026-12-14.

A release page has no draft banner, and search engines can list it. It
leaves out each missing part:

- a person with no `role` or no bio shows the name only;
- a person with no `photo` shows the initials;
- the contact part with no `address` shows its title and text, with no
  button;
- the community part with no `address` shows its image, title, and text,
  with no button.

## Photos and other files

Files in `web/` go to the site as they are. Put a photo at
`web/team/<name>.jpg` and name it in the metadata as `photo: team/<name>.jpg`.
A square photo of 320 by 320 pixels or more fits the card.

Markdown can hold HTML. Do not add a script, an iframe, or a file from another
host: the site promises that it loads none.
