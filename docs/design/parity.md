# Design parity with superlogical.com (NAK-1480)

The owner asked on 2026-12-26 for iterations that bring this site closer to
`superlogical.com`, its product page `/rex`, and their child pages. This file
holds the scores and the gaps of each iteration.

## Limits

- Match the structure, the rhythm, and the quality. Copy no text, image,
  logo, or code.
- Captures of the reference stay on the local machine. Do not commit them.
- Only a demo page loads other scripts, and no file comes from another host.
- The owner accepts a preview before each push.

## Method

1. Capture the two pages of each pair at 1360 and 390 pixels, in light and
   dark colors. `node tool/parity/capture.mjs ref` and
   `node tool/parity/capture.mjs ours <address of the preview>` do this, and
   measure the headings. The results go to `build/parity/`, which Git
   ignores. Open its `index.html`.
2. Give each subject 0 to 5. 5 is the same level as the reference. 3 is a
   clear difference that does not disturb. 1 is a different approach. A dash
   shows a subject that the reference page does not have.
3. Fix the three largest gaps. Write a test when a gap is a rule.

One agent gives the scores by eye, with the measurements. They show a
direction and are not a measurement of quality.

| Pair | Reference | Ours |
|---|---|---|
| home | `/` | `/` |
| vision | `/vision` | `/vision/` |
| updates | `/updates` | `/updates/` |
| article | `/updates/rex-available-to-everyone` | `/updates/a-new-front-door/` |
| product | `/rex` | `/projects/atode/` |
| download | `/rex/download` | `/projects/atode/download/` |
| docs | `/rex/docs/` | `/projects/atode/docs/` |
| doc | `/rex/docs/linux/installation` | `/projects/atode/docs/self-host/` |
| changelog | `/rex/changelog` | `/projects/atode/changelog/` |
| legal | `/privacy`, `/terms` | `/privacy/`, `/terms/`, and the two pages of Atode |

On 2026-12-26 the reference sent `/updates` to its newest article, and
`/rex/docs/` to its first doc page.

## Iteration 0: the start (commit `97c779b`)

| Pair | Layout | Type | Space | Imagery | Motion | Navigation | Footer | Mean |
|---|---|---|---|---|---|---|---|---|
| home | 1 | 1 | 2 | 3 | 2 | 3 | 3 | 2.1 |
| vision | 2 | 1 | 3 | 3 | 1 | 3 | 3 | 2.3 |
| updates | 2 | 1 | 3 | 3 | - | 3 | 3 | 2.5 |
| article | 3 | 1 | 3 | 2 | - | 3 | 3 | 2.5 |
| product | 1 | 1 | 2 | 3 | 1 | 3 | 3 | 2.0 |
| download | 1 | 1 | 2 | 1 | - | 3 | 3 | 1.8 |
| docs | 2 | 1 | 3 | - | - | 2 | 2 | 2.0 |
| doc | 4 | 1 | 3 | - | - | 3 | 2 | 2.6 |
| changelog | 3 | 1 | 3 | - | - | 4 | 3 | 2.8 |
| legal | 4 | 1 | 3 | - | - | 3 | 3 | 2.8 |

### Gaps, the largest first

1. **Type, on every page.** The reference is quiet: a page title of 28 to 58
   pixels, a feature title of 21 to 27 pixels, and a weight of 400 to 500.
   The first words are strong and the next words are gray, in one size. Ours
   has 60 to 96 pixels and a weight of 800.
2. **Product page.** The reference is a mosaic: rounded panels with a gap of
   6 pixels, and one, two, or three panels in a row. The text is in the
   panel with its picture. Ours repeats one row of two halves six times.
3. **Home page.** The reference is one screen with two panels: the product
   and the vision. Ours has seven tall parts, 6300 pixels in total, and the
   product is below the first screen.
4. **Download page.** The reference has a grid of panels in groups, with an
   icon for each platform. Ours is one long list.
5. **Docs.** The reference opens the first doc page, with a search field,
   and titles of 28 pixels. Ours has an index page and no search. A search
   needs a script, so it is outside the rules of this site.
6. **Vision page.** The reference has a long text on the left, and a tall
   picture next to it. Ours is short, because the text is a draft.
7. **Motion.** The reference moves words, pictures, and a drawn background
   with scripts. Ours has a fade in CSS.
8. **Article.** The reference has pictures between the paragraphs, wider
   than the text.
9. **Changelog.** The reference puts the date in a column at the left.
10. **Footer.** The reference has one thin line in a monospace font.

Our menu bar and the product bar are a decision of the owner (2026-12-26).
The reference home page has no menu bar. This is not a gap to close.

## Iteration 1 (2026-12-26): type, product page, and home page

| Pair | Layout | Type | Space | Imagery | Motion | Navigation | Footer | Mean |
|---|---|---|---|---|---|---|---|---|
| home | 3 | 4 | 4 | 4 | 2 | 3 | 3 | 3.3 |
| vision | 2 | 3 | 3 | 3 | 1 | 3 | 3 | 2.6 |
| updates | 2 | 4 | 3 | 3 | - | 3 | 3 | 3.0 |
| article | 3 | 4 | 3 | 2 | - | 3 | 3 | 3.0 |
| product | 4 | 4 | 4 | 3 | 1 | 3 | 3 | 3.1 |
| download | 1 | 4 | 2 | 1 | - | 3 | 3 | 2.3 |
| docs | 2 | 3 | 3 | - | - | 2 | 2 | 2.4 |
| doc | 4 | 3 | 3 | - | - | 3 | 2 | 3.0 |
| changelog | 3 | 4 | 3 | - | - | 4 | 3 | 3.4 |
| legal | 4 | 3 | 3 | - | - | 3 | 3 | 3.2 |

What changed:

1. **Type.** A page title has 52 pixels and a feature title 21, with a weight
   of 500. The next words are gray. Rule: SITE-AC41.
2. **Product page.** Panels with a gap of 6 pixels: three columns in the first
   screen, one dark panel, and features in rows of one, three, and two. Our
   own art is the sign 後で behind the statement. Rule: ATODE-AC15.
3. **Home page.** The first screen has the company and the product side by
   side. The other parts are panels too. The page is about 2300 pixels tall.
   It was 6300. Rule: SITE-AC42.

This changes two earlier requests of the owner on 2026-12-26: a larger type
scale, and one statement in display type. The statement keeps its own panel,
in a smaller size.

What stays different on purpose: the menu bar, and the projects, the beliefs,
the team, and the contact part on the home page. The owner asked for them.

Next, the largest first: the download page as a grid of panels, the docs page,
and the vision page. The vision page needs the final text of the owners.

## Iteration 2 (2026-12-26): download, docs, and vision

The three pairs with the lowest scores. The other pairs have new captures and
no change in their score.

| Pair | Layout | Type | Space | Imagery | Motion | Navigation | Footer | Mean | Before |
|---|---|---|---|---|---|---|---|---|---|
| home | 3 | 4 | 4 | 4 | 2 | 3 | 3 | 3.3 | 3.3 |
| vision | 4 | 4 | 4 | 4 | 2 | 3 | 3 | 3.4 | 2.6 |
| updates | 2 | 4 | 3 | 3 | - | 3 | 3 | 3.0 | 3.0 |
| article | 3 | 4 | 3 | 2 | - | 3 | 3 | 3.0 | 3.0 |
| product | 4 | 4 | 4 | 3 | 1 | 3 | 3 | 3.1 | 3.1 |
| download | 5 | 4 | 4 | 3 | - | 3 | 3 | 3.7 | 2.3 |
| docs | 4 | 4 | 4 | - | - | 3 | 3 | 3.6 | 2.4 |
| doc | 4 | 4 | 4 | - | - | 4 | 3 | 3.8 | 3.0 |
| changelog | 3 | 4 | 3 | - | - | 4 | 3 | 3.4 | 3.4 |
| legal | 4 | 3 | 3 | - | - | 3 | 3 | 3.2 | 3.2 |

What changed:

1. **Download page.** One panel with the title, then a row for each group:
   a label, and two or three panels. Each panel has our own drawing, the
   status, the requirement, and the links. Windows and iPhone say that no
   version exists. Rules: ATODE-AC16 and ATODE-AC17.
2. **Docs.** The first page and each guide have the groups at the side. The
   first page is a list of links with one line for each. A guide shows its
   own headings below its link. The text is gray and a title has 28 pixels.
   Rule: ATODE-AC5.
3. **Vision page.** The text and the team are in one column, next to one tall
   drawing that stays on the screen. The first paragraph is the statement,
   and the headings are quiet labels. The text did not change and is a draft.
   Rule: SITE-AC43.

What stays different on purpose:

- The platforms have a drawing of a device, not the logo of another company.
- Our panels have one more text, for example that macOS blocks the app. The
  page is taller because of it.
- The docs open a list, not the first guide. They have no search, because a
  search needs a script.
- The portraits are larger than in the reference, because the two people have
  no role and no bio yet.
- The vision page has no moving words. That is the idea of the reference.

## Change after iteration 2 (2026-12-27): the live demo

The frames of the product page show the live demo (NAK-1481). A window now
fits its panel. Before, it was wider than its panel, for larger text. A
visitor could then not reach the right side of the app. The scores did not
change, because nobody measured the page again.

Next, the largest first: the list of the updates and the article (pictures
between the paragraphs), the motion of the product page, and the footer. The
vision page needs the final text of the owners.
