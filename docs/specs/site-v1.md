# Site v1 spec: Genkan, the NakamaDevs company website

Status: first public version. The site builds and passes its tests. The
repository is public. The deploy to `nakamadevs.com` waits for the owner
steps in [the deploy guide](../deploy.md). See [Open items](#open-items).

## Goal

A person opens `https://nakamadevs.com/` or `https://www.nakamadevs.com/` and
sees who NakamaDevs is: what the company does, what it made, and the two
people, Kei and Hector. The page is one static HTML document. It loads fast,
works with no JavaScript, and collects no data. The site is in English at `/`
and in Spanish at `/es/`.

## Owner decisions

The owner gave these on 2026-12-12, in the session that made this
repository.

| Subject | Decision |
|---|---|
| Repository | A new NakamaDevs repository, not a folder in `NakamaDevs/atode`. |
| Stack | Jaspr and shadcn. |
| Hosting | Static files on Cloudflare. The `nakamadevs.com` zone is already on Cloudflare. |
| Sections | A bold hero with services, products and open source, the team (Kei and Hector), and a contact call to action. |
| People | The owner sends the texts and photos later. Until then a release page leaves the missing parts out. |
| Public | 2026-12-14: the current version goes public, because Google Play can need the site. A missing part must not stop a release build. |
| Name | A Japanese name. The session chose Genkan (玄関, the entrance of a house). The owner can change it. |
| Linear | Team `NAK`, project `Genkan`. |
| Visibility | Public, with GitHub-hosted runners for CI. The repository must hold no sensitive data. |
| Content | Markdown files that the owner and Kei can change. Every page comes from the local folder structure, and the metadata of each file feeds the page. |
| Style | In the style of the Software Mansion website: an original design, not a copy of its layout, texts, or art. |

## Structure (NAK-1478)

The owner asked on 2026-12-26 for a company site with a short home page,
product sites below a path of the same host, and one shared footer. The
model is the structure of `superlogical.com`. The words and the design are
our own.

| Address | Page | Source in `content/` |
|---|---|---|
| `/` | The home page: the statement, the product announcement, the beliefs, the projects, a link to the team, and the contact part | `index.md` and the `_` folders |
| `/projects/` | Each product and open source project | `projects/index.md`, `_projects/` |
| `/vision/` | The plan, the team at `#team`, and the community part | `vision.md`, `_team/`, `_community/` |
| `/projects/<slug>/` | The page of a product | `projects/<slug>.md`, or the folder `projects/<slug>/` |
| `/updates/` | The list of the articles, the newest first | `updates/index.md` |
| `/updates/<slug>/` | One article | `updates/<date>-<slug>.md` |
| `/privacy/` | The privacy page of the site | `privacy.md` |
| `/terms/` | The terms of the site | `terms.md` |

Each address has a Spanish page below `/es/`.

- **Products.** The name of a file in `_projects/` is the slug of the product.
  A card links to `/projects/<slug>/` when that page exists. If not, it
  links to the repository. The privacy page and the terms of a product go
  below the path of the product. Atode has a product site:
  [atode-site-v1.md](atode-site-v1.md) (NAK-1479).
- **Team.** The portraits are on `/vision/#team`. The home page shows a
  small part with the names and a link. That part keeps the address
  `/#team`, so an old link still works.
- **Contact.** The home page keeps the contact part, because the owner
  asked for it on 2026-12-12.
- **Footer.** Each page has the links of `index.md`: Updates, Privacy,
  Terms, GitHub, X, and Discord. A link to a page of the site is a path,
  such as `/privacy/`. The build stops when the page does not exist.
- **Updates.** The author of an article is a name that the file gives. The
  first article names the company, because no person wrote it.

## Navigation and look (NAK-1479)

The owner reviewed the preview on 2026-12-26 and asked for these changes.

- **Menu.** Projects, Vision, and Updates, then the language, the color
  switch, and Contact. Each item is a page, and goes to the same address
  from every page. The beliefs stay a part of the home page and are not in
  the menu. `aria-current` is `page` on the link of the current page, and
  `true` on the link of a page above it.
- **Phone.** Below 768 pixels a `<details>` element opens the same links.
  It needs no script. Contact stays in the bar.
- **Product menu.** Each product page has a second bar: the icon and the
  name of the product, Download, Demo, Docs, Changelog, and GitHub.
- **Look.** Since NAK-1480 the pages are rounded panels with a small space
  between them, and quiet type. [parity.md](../design/parity.md) has the
  scores and the reasons. The announcement shows the UI of the product in a window and a phone, on the
  hills of `web/art/`. A project card shows the UI or an icon. Each article
  has a cover.
- **Art.** The hills, the cover, and the icons of SDLC, Bunko, and Myaku are
  drawings of the agent for this site. They are not official logos. The
  Atode icon comes from the Atode repository.
- **Movement.** CSS only: the first part of a page comes in, and a card
  rises under the pointer. All of it is inside
  `prefers-reduced-motion: no-preference`.

## Design

- **Jaspr 0.23.5 on the Dart VM.** `lib/build.dart` renders each page with
  `renderComponent` and writes HTML files. No `build_runner` and no client
  bundle. The one script is `web/theme.js`, for the color switch and the
  live frames of the demo (NAK-1481).
- **shadcn_jaspr 0.4.3** gives the Card, Badge, and Avatar components. It
  comes from the NakamaDevs fork, pinned to one commit (NAK-1444,
  [dependencies](../dependencies.md)). The
  package asks for `jaspr ^0.22.0`. `pubspec.yaml` overrides Jaspr to 0.23.5,
  the pin of `NakamaDevs/atode`. The components compile and render with it,
  and SITE-AC9 proves it.
- **Languages (NAK-1451).** `content/` holds the English files and
  `content/es/` the Spanish files, with the same structure. The loader reads
  each as a site of its own. `lib/src/site.dart` holds the words that are
  not in a content file, such as the button labels, for each language. The
  head of a page names the same page in the other language with `hreflang`.
  The site does not select a language from the browser setting: the visitor
  uses the link in the top bar.
- **Color switch (NAK-1451).** The dark colors come from a `dark` class on
  the root element, as in shadcn/ui. `web/theme.js` sets the class from the
  selection that the browser stored, and changes it when the visitor uses
  the button. The file runs in the head, so a page shows no flash of the
  other colors. With no stored selection the page has no class and the
  stylesheet follows the system setting. Thus a browser with no JavaScript
  gets correct colors, and only the button does nothing. The selection
  stays in `localStorage` of the browser. The site sends it nowhere.
- **Link buttons.** `ShadButton` makes a `<button>`, which cannot be a link.
  `LinkButton` in `lib/src/site.dart` puts the shadcn button classes on an
  `<a>`.
- **Tailwind CSS 4.3.5, standalone CLI**, pinned in `mise.toml` with
  checksums in `mise.lock`. It needs no Node. The build names each source:
  `styles/site.tw.css`, `lib/`, and four files of shadcn_jaspr. So the
  stylesheet holds only the classes that the site uses (45 KB).
- **Theme.** `styles/site.tw.css` is the shadcn_jaspr theme file with a
  brand palette, a system font stack, and dark colors that follow the system
  setting until the visitor selects one. The page loads no font and no file from another host.
- **Content.** All words and links are Markdown files in `content/`. Each
  file starts with YAML metadata between two `---` lines. The folder decides
  what a file is: the home page, a part of the home page, or a page of its
  own. `docs/content.md` gives the rules. The `markdown` 7.3.1 and `yaml`
  3.1.4 packages read the files.
- **Metadata.** It gives the page title, the description for search engines,
  the menu label, the order, the links, the photo, and the draft state. An
  unknown key or a wrong value stops the build with the file name.
- **Texts of today.** The product texts come from the public descriptions of
  the repositories. The headline, the lead, the service texts, and the
  contact text are a proposal of the agent. The owner made the current
  version public on 2026-12-14.
- **Logo (NAK-1449).** The owner asked for the ND mark on 2026-12-14. The
  mark is an SVG drawing in the top bar. It uses `currentColor`, so it
  follows the light and dark colors. `web/` holds the icons and two images:
  `og-image.png` for link previews and `community.jpg` for the community
  part. `hero.webp` is the picture in the hero: three tiles with the two
  people, their cats, and the ND mark. It and the two portraits in
  `web/team/` are raster pictures in a 1990s mecha anime style. `hero-2x.webp`
  is the same picture at 1200 pixels, for a screen with two pixels for each
  point. The portraits are 800 pixels wide, because a team tile shows them
  at up to 550 points. The circuit art in the two images comes from an image that the
  owner made with Midjourney in 2023.
- **Link previews.** Each page has Open Graph metadata. A preview needs a
  complete image address, so `lib/src/site.dart` holds the origin
  `https://nakamadevs.com`.
- **Open items.** `SiteContent.openItems` lists each file with
  `draft: true` and each missing part. The build command prints the list.
  It never stops a build. A release page leaves a missing part out. A
  draft build shows a note for it, a banner, and asks search engines not
  to index the page.
- **Deploy.** A Cloudflare Worker with static assets serves `build/site`
  on `nakamadevs.com` and `www.nakamadevs.com`. `wrangler` is pinned in
  `package-lock.json`. See [the deploy guide](../deploy.md).

## Acceptance criteria

Each criterion names its proof. The tests are in `test/`.

| ID | Criterion | Proof |
|---|---|---|
| SITE-AC1 | The home page is one HTML document with one `h1`. The page at `/` is in English. | `render_test.dart` |
| SITE-AC2 | The home page has the sections `top`, `announcement`, `statement`, `services`, `projects`, `team`, and `contact`, in this order. | `render_test.dart` |
| SITE-AC3 | Every service shows its title and text. | `render_test.dart` |
| SITE-AC4 | Every product shows its name with a link to its own page, or to a public NakamaDevs repository when it has no page. | `content_test.dart`, `render_test.dart` |
| SITE-AC5 | Kei and Hector each have a card on the vision page. A card shows the photo, or the initials while the photo is missing. | `content_test.dart`, `render_test.dart` |
| SITE-AC6 | The contact button shows only when the content has a contact address. | `render_test.dart` |
| SITE-AC7 | A release build with open items builds. Its pages have no draft banner and no note for a missing part: no role, no bio, and no contact button. A file with `draft: true` is an open item. | `content_test.dart`, `build_test.dart`, `render_test.dart` |
| SITE-AC8 | A draft page shows a draft banner and has `noindex, nofollow`. A release page has neither. | `render_test.dart` |
| SITE-AC9 | The pages use the shadcn components: card, badge, avatar, and the button classes. | `render_test.dart` |
| SITE-AC10 | The pages hold no script text. Only the page of a product with a demo holds an iframe, in a `<template>`, and it shows that demo (ATODE-AC19). They load one script, `/theme.js`, and no script, stylesheet, icon, or image from another host. The one exception is the pinned demo at `/projects/<slug>/demo/`: it is the only page that can load other scripts, from the same host only. | `render_test.dart`, `product_test.dart`, `demo_test.dart` |
| SITE-AC11 | The not-found page shows the text of `content/404.md`, works at any address, and has `noindex`. | `render_test.dart` |
| SITE-AC12 | A build writes `index.html`, `404.html`, `styles.css`, and the files of `web/`: `favicon.svg`, `favicon.ico`, `apple-touch-icon.png`, `og-image.png`, `community.jpg`, and `hero.svg`. | `build_test.dart` |
| SITE-AC13 | The stylesheet holds the theme and the classes of the components, has no `@import` and no `url(`, and is smaller than 60 KB. | `build_test.dart` |
| SITE-AC14 | A missing Tailwind CLI gives a plain error that names the CLI. | `build_test.dart` |
| SITE-AC15 | `tool/build.dart` exits with 2 for an unknown argument. | `build_test.dart` |
| SITE-AC16 | The loader reads the folder structure: `index.md` is the home page, each `_` folder is a part with its cards, and the text below the metadata is Markdown. | `content_test.dart` |
| SITE-AC17 | A wrong file stops the build with an error that names the file: no metadata, bad YAML, an unknown key, a missing key, an address that is not `https://`, a photo that is not in `web/`, a missing file, two files for one page, an unknown `_` folder, and a bad page path. | `content_test.dart` |
| SITE-AC18 | Each other Markdown file is a page at its path, with its title, description, and text. A file in `web/` with the same address stops the build. | `content_test.dart`, `render_test.dart`, `build_test.dart` |
| SITE-AC19 | The menu has Projects, Vision, and Updates, then each other page with a `nav`, then the contact part. The same links are in a `<details>` element for a phone. | `render_test.dart` |
| SITE-AC20 | The stylesheet and the icon have absolute addresses, so a page at any depth finds them. | `render_test.dart` |
| SITE-AC21 | The footer of every page shows the `links` of `content/index.md`, in the order of the file. Each address starts with `https://`, or is the path of a page in the same language. A path without a page stops the build. | `content_test.dart`, `render_test.dart` |
| SITE-AC22 | With `content/_community/index.md`, the vision page has a `community` part with the image, the title, and the text. The button shows only with an address. A missing address is an open item. Without the file, the page has no such part. | `content_test.dart`, `render_test.dart` |
| SITE-AC23 | Each page names `favicon.ico`, `apple-touch-icon.png`, and the link preview image `https://nakamadevs.com/og-image.png`. | `render_test.dart` |
| SITE-AC24 | The top bar shows the ND mark as a drawing in the page, in the color of the text. | `render_test.dart` |
| SITE-AC25 | With `content/es/`, the build writes the same site in Spanish below `/es/`. The texts, the words of the page, and the links of a Spanish page are Spanish. Each page links to itself in the other language, or to the home page of that language. Content with no language folder has no language link. | `render_test.dart`, `build_test.dart` |
| SITE-AC26 | Each page has one color switch: a shadcn ghost button in the top bar. | `render_test.dart` |
| SITE-AC27 | A file in `_projects/` with a page at `projects/<slug>` links to `/projects/<slug>/`, in the same language and the same tab. A page below `projects/` for an unknown product stops the build. | `content_test.dart`, `render_test.dart` |
| SITE-AC28 | With `content/_announcement/index.md`, the home page announces one product, with a button to that product. Without the file, the first button of the hero goes to `/projects/`. An unknown product stops the build. | `content_test.dart`, `render_test.dart` |
| SITE-AC29 | `/vision/` shows the text of `vision.md` and the section `team`. The home page links to `/vision/` and to `/vision/#team`. | `render_test.dart`, `build_test.dart` |
| SITE-AC30 | `/updates/` lists each article with its date, title, author, and description, the newest first. | `content_test.dart`, `render_test.dart` |
| SITE-AC31 | An article shows its title, date, author, and text. It links to the previous article, when there is one, and to the list. The date is in the language of the page. | `render_test.dart` |
| SITE-AC32 | A wrong article stops the build with an error that names the file: a bad file name, a date that does not exist, a `date` that differs from the file name, a missing `author`, and two articles with one slug. | `content_test.dart` |
| SITE-AC33 | In the built site, each link to the site itself goes to a file, and each `#` part of such a link exists on that page. | `build_test.dart` |
| SITE-AC34 | Each page of the real site exists in English and in Spanish. | `content_test.dart` |
| SITE-AC35 | The menu marks the link of the current page with `aria-current="page"`, and the link of a page above it with `aria-current="true"`. | `render_test.dart` |
| SITE-AC36 | `/projects/` and the home page show each project with its link, and with a picture of its UI or its icon. | `render_test.dart` |
| SITE-AC37 | The announcement of a product with a site shows its UI on a computer and on a phone, in light and dark colors. | `render_test.dart` |
| SITE-AC38 | The list of the articles and the article show the cover and its text. | `render_test.dart` |
| SITE-AC39 | Each animation and transition of `styles/site.tw.css` is inside `prefers-reduced-motion: no-preference`. | `render_test.dart` |
| SITE-AC40 | In the built site, each link of the menu and of the product menu goes to a built page, and a `#` part of it exists there. The addresses are the same on every page of a language. | `build_test.dart` |
| SITE-AC41 | The headings are quiet: no bold weight, and no size above `text-6xl`. | `render_test.dart`, `product_test.dart` |
| SITE-AC42 | The first screen of the home page has two panels: the company, and the announced product with its UI. | `render_test.dart` |
| SITE-AC43 | The vision page has the text and the team in one column, next to one tall picture of our own. The text of `vision.md` shows complete and in its order. | `render_test.dart` |

Not covered by a test: how the page looks. One person looked at the draft in
Chrome at 1360 by 900 pixels, with dark colors only. For NAK-1451 one person
looked at the Spanish page at 812 pixels wide, in light and dark colors.
For NAK-1479 an agent looked at screenshots at 390 and 1360 pixels wide, in
light and dark colors. Nobody checked a screen reader, or measured the color
contrast.

## Open items

Decisions for the owner:

1. **Texts.** The owner gave the direction for the headline, the lead, and
   the four belief texts on 2026-12-14. The owner shortened the contact text.
2. **People.** In `content/_team/kei.md` and `content/_team/hector.md`: the
   role, a photo, the links, and a short bio.
3. **Main host.** Which of `nakamadevs.com` and `www.nakamadevs.com` is the
   main address, and which redirects.
4. **License.** The repository has no `LICENSE` file.
5. **Vision.** The text of `vision.md` is a draft of the agent.
6. **Terms.** `terms.md` is a draft of the agent, not legal advice. It has
   no legal name, no address, no applicable law, and no rule for the use of
   the texts and pictures. The owner supplies them.
7. **First article.** The text and the author name of the first article.
8. **Press kit.** The footer has no press kit link, because no press kit
   exists.

Work that is not done:

- The first deploy. The repository part is done. The owner steps are in
  [the deploy guide](../deploy.md): the API token, the two secrets, and
  the removal of the Namecheap parking records.
- The final privacy page (NAK-1456). `content/privacy.md` and
  `content/es/privacy.md` are drafts at `/privacy/` and `/es/privacy/`,
  linked from the footer. They cover the site only and link to the Atode
  policy. The text is an owner decision. A release build shows a draft
  page with no banner, so do not push it before the owners approve the
  text and remove `draft: true` and the draft sentence.
  `test/privacy_test.dart` keeps the page equal to the contact address,
  to the stored value of `web/theme.js`, and to the Atode policy address.
- A release workflow and a changelog.
- The GitHub settings: the protected `main`, secret scanning, and push
  protection.

## Risks

- **shadcn_jaspr is a small package.** One maintainer, last release on
  2026-03-23, 153 downloads in 30 days. It does not support Jaspr 0.23 by
  its own constraint. The site uses three of its components. If the package
  stops, copy those three files into `lib/`, as shadcn/ui itself is used.
  Since NAK-1444 the source comes from the NakamaDevs fork, so the site
  still builds if the upstream repository goes away.
- **The Jaspr override** can hide a real conflict in a later Jaspr version.
  The tests render every page, so a break shows in `mise run verify`.
- **Markdown can hold HTML.** A person who can change `content/` can put
  any HTML on a page. SITE-AC10 finds a second script or a wrong iframe only on the
  pages that the tests render. Review each content change.
- **Jaspr prints a warning** on each render that no client script exists.
  The site has no Jaspr client script by design. `theme.js` is plain
  JavaScript in `web/`.
