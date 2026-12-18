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

## Design

- **Jaspr 0.23.5 on the Dart VM.** `lib/build.dart` renders each page with
  `renderComponent` and writes HTML files. No `build_runner` and no client
  bundle. The one script is `web/theme.js`, for the color switch.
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
  stylesheet holds only the classes that the site uses (32 KB).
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
| SITE-AC2 | The page has the sections `top`, `services`, `work`, `team`, and `contact`, and the menu links to the last four. | `render_test.dart` |
| SITE-AC3 | Every service shows its title and text. | `render_test.dart` |
| SITE-AC4 | Every product shows its name with a link to a public NakamaDevs repository. | `content_test.dart`, `render_test.dart` |
| SITE-AC5 | Kei and Hector each have a card. A card shows the photo, or the initials while the photo is missing. | `content_test.dart`, `render_test.dart` |
| SITE-AC6 | The contact button shows only when the content has a contact address. | `render_test.dart` |
| SITE-AC7 | A release build with open items builds. Its pages have no draft banner and no note for a missing part: no role, no bio, and no contact button. A file with `draft: true` is an open item. | `content_test.dart`, `build_test.dart`, `render_test.dart` |
| SITE-AC8 | A draft page shows a draft banner and has `noindex, nofollow`. A release page has neither. | `render_test.dart` |
| SITE-AC9 | The pages use the shadcn components: card, badge, avatar, and the button classes. | `render_test.dart` |
| SITE-AC10 | The pages hold no iframe and no script text. They load one script, `/theme.js`, and no script, stylesheet, icon, or image from another host. | `render_test.dart` |
| SITE-AC11 | The not-found page shows the text of `content/404.md`, works at any address, and has `noindex`. | `render_test.dart` |
| SITE-AC12 | A build writes `index.html`, `404.html`, `styles.css`, and the files of `web/`: `favicon.svg`, `favicon.ico`, `apple-touch-icon.png`, `og-image.png`, `community.jpg`, and `hero.svg`. | `build_test.dart` |
| SITE-AC13 | The stylesheet holds the theme and the classes of the components, has no `@import` and no `url(`, and is smaller than 60 KB. | `build_test.dart` |
| SITE-AC14 | A missing Tailwind CLI gives a plain error that names the CLI. | `build_test.dart` |
| SITE-AC15 | `tool/build.dart` exits with 2 for an unknown argument. | `build_test.dart` |
| SITE-AC16 | The loader reads the folder structure: `index.md` is the home page, each `_` folder is a part with its cards, and the text below the metadata is Markdown. | `content_test.dart` |
| SITE-AC17 | A wrong file stops the build with an error that names the file: no metadata, bad YAML, an unknown key, a missing key, an address that is not `https://`, a photo that is not in `web/`, a missing file, two files for one page, an unknown `_` folder, and a bad page path. | `content_test.dart` |
| SITE-AC18 | Each other Markdown file is a page at its path, with its title, description, and text. A file in `web/` with the same address stops the build. | `content_test.dart`, `render_test.dart`, `build_test.dart` |
| SITE-AC19 | The menu comes from the metadata: the `nav` of each part, then each page that has a `nav`, then the contact part. | `render_test.dart` |
| SITE-AC20 | The stylesheet and the icon have absolute addresses, so a page at any depth finds them. | `render_test.dart` |
| SITE-AC21 | The footer shows the `links` of `content/index.md`, in the order of the file. Each address starts with `https://`. | `content_test.dart`, `render_test.dart` |
| SITE-AC22 | With `content/_community/index.md`, the home page has a `community` part with the image, the title, and the text. The button shows only with an address. A missing address is an open item. Without the file, the page has no such part. | `content_test.dart`, `render_test.dart` |
| SITE-AC23 | Each page names `favicon.ico`, `apple-touch-icon.png`, and the link preview image `https://nakamadevs.com/og-image.png`. | `render_test.dart` |
| SITE-AC24 | The top bar shows the ND mark as a drawing in the page, in the color of the text. | `render_test.dart` |
| SITE-AC25 | With `content/es/`, the build writes the same site in Spanish below `/es/`. The texts, the words of the page, and the links of a Spanish page are Spanish. Each page links to itself in the other language, or to the home page of that language. Content with no language folder has no language link. | `render_test.dart`, `build_test.dart` |
| SITE-AC26 | Each page has one color switch: a shadcn ghost button in the top bar. | `render_test.dart` |

Not covered by a test: how the page looks. One person looked at the draft in
Chrome at 1360 by 900 pixels, with dark colors only. For NAK-1451 one person
looked at the Spanish page at 812 pixels wide, in light and dark colors.
Nobody checked a phone width, a screen reader, or the color contrast.

## Open items

Decisions for the owner:

1. **Texts.** The owner gave the direction for the headline, the lead, and
   the four belief texts on 2026-12-14. The owner shortened the contact text.
2. **People.** In `content/_team/kei.md` and `content/_team/hector.md`: the
   role, a photo, the links, and a short bio.
3. **Main host.** Which of `nakamadevs.com` and `www.nakamadevs.com` is the
   main address, and which redirects.
4. **License.** The repository has no `LICENSE` file.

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
  any HTML on a page. SITE-AC10 finds a second script or an iframe only on the
  pages that the tests render. Review each content change.
- **Jaspr prints a warning** on each render that no client script exists.
  The site has no Jaspr client script by design. `theme.js` is plain
  JavaScript in `web/`.
