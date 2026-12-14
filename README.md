# Genkan

Genkan (玄関, the entrance of a house) is the NakamaDevs company website for `nakamadevs.com` and `www.nakamadevs.com`. The home
page has a hero, the services, the products and open source projects, the
team, and a contact section. Each other Markdown file is a page of its own.

**Status: draft.** Some texts and photos are placeholders. The site is not
deployed. See [the spec](docs/specs/site-v1.md) for the open items.

## Stack

| Part | Tool | Version |
|---|---|---|
| Language | Dart | 3.14.1 |
| Pages | Jaspr, rendered to static HTML on the Dart VM | 0.23.5 |
| Components | shadcn_jaspr (Card, Badge, Avatar), from the [NakamaDevs fork](docs/dependencies.md) | 0.4.3 |
| Content | Markdown with YAML metadata (`markdown`, `yaml`) | 7.3.1, 3.1.4 |
| Stylesheet | Tailwind CSS standalone CLI | 4.3.5 |

The page needs no JavaScript and loads nothing from another host.

## Commands

Install the tools once with `mise install`. Then:

| Command | What it does |
|---|---|
| `mise run site:build` | Builds the draft site into `build/site`. |
| `mise run site:serve` | Serves `build/site` on `http://127.0.0.1:8788/`. |
| `mise run site:build:release` | Builds the release site. It fails while the content has open items. |
| `mise run verify:quick` | Resolves the packages, checks the format, and analyzes the code. |
| `mise run verify` | Runs the organization gates, `verify:quick`, and the tests. |

## Change the content

All words and links are Markdown files in `content/`. Change a file, then run
`mise run site:build` and `mise run site:serve`. The build prints what is
still open. [docs/content.md](docs/content.md) gives all the rules.

```text
content/
  index.md            the home page: titles, headline, lead text
  404.md              the page for an address that does not exist
  _services/          a part of the home page; one file for each card
  _work/              the products and open source projects
  _team/              the people; one file for each person
  _contact/index.md   the contact part
  about.md            (example) a page of its own, at /about/
web/                  files that go to the site as they are: photos, the icon
```

To add your details, change your file in `content/_team/`:

```markdown
---
name: Your Name
order: 1
role: What you do, in a few words
photo: team/your-name.jpg
links:
  GitHub: https://github.com/your-login
---
A short bio, in Markdown. One or two paragraphs.
```

Put the photo at `web/team/your-name.jpg`.

## Governance

The repository follows Kaicho engineering governance 2.2.0. The team and the
project are in `.nakama/repository.toml`. Agents read `AGENTS.md`.
