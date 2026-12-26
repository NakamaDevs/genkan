# Genkan

Genkan (玄関, the entrance of a house) is the NakamaDevs company website for `nakamadevs.com` and `www.nakamadevs.com`. The home
page has a hero, a product announcement, the beliefs, the projects, a link to
the team, and a contact section. A product can have its own page below
`/projects/`. The team is on `/vision/`, and the articles are on `/updates/`.
Each other Markdown file is a page of its own.

**Status: public site, first version.** Some parts of the content are
missing, and the page leaves them out. See [the spec](docs/specs/site-v1.md)
for the open items and [the deploy guide](docs/deploy.md).

## Stack

| Part | Tool | Version |
|---|---|---|
| Language | Dart | 3.14.1 |
| Pages | Jaspr, rendered to static HTML on the Dart VM | 0.23.5 |
| Components | shadcn_jaspr (Card, Badge, Avatar), from the [NakamaDevs fork](docs/dependencies.md) | 0.4.3 |
| Content | Markdown with YAML metadata (`markdown`, `yaml`) | 7.3.1, 3.1.4 |
| Stylesheet | Tailwind CSS standalone CLI | 4.3.5 |

The site is in English at `/` and in Spanish at `/es/`. A page works with no
JavaScript and loads nothing from another host. Its one script, `web/theme.js`,
serves the button that changes between the light and the dark colors. Only the
[Atode demo](docs/specs/atode-site-v1.md#the-demo) will have scripts of its
own, from the same host. It does not exist yet.

## Commands

Install the tools once with `mise install`. Then:

| Command | What it does |
|---|---|
| `mise run site:build` | Builds the draft site into `build/site`. |
| `mise run site:serve` | Serves `build/site` on `http://127.0.0.1:8788/`. |
| `mise run site:build:release` | Builds the public site: no draft banner, and each missing part left out. |
| `mise run deploy:check` | Builds the public site and checks the deploy without a login. |
| `mise run site:deploy` | Deploys to Cloudflare. It needs the two Cloudflare variables. |
| `mise run site:live` | Checks that the public names serve the site. |
| `mise run atode:releases -- <folder>` | Compares the Atode changelog entries with an Atode checkout. |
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
  _projects/          the products and open source projects
  _team/              the people; one file for each person (on /vision/)
  _announcement/      the product that the home page announces (optional)
  _contact/index.md   the contact part
  _community/index.md the community part (optional)
  vision.md           the plan; its page also shows the team
  projects/atode/     the site of a product: home, download, guide, changelog
  updates/            the articles; one file for each, <date>-<slug>.md
  privacy.md          a page of its own, at /privacy/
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

## MCP servers for agents

The repository gives Claude Code and Codex one MCP server for development:
the Dart MCP server of the Dart SDK (`dart mcp-server`).

| File | Agent |
|---|---|
| `.mcp.json` | Claude Code |
| `.codex/config.toml` | Codex. It reads the file only in a trusted project. |

Each file starts the server with `mise exec -- dart mcp-server`, so the
server comes from the Dart SDK that `mise.toml` pins. Run `mise install`
first.

The server lets an agent do these things without a shell command:

- analyze the code and get the errors of the Dart analyzer;
- resolve a symbol, and find its documentation and its signature;
- run `dart pub` commands and search pub.dev;
- read the files of a package dependency;
- connect to a running Dart or Flutter app to read its runtime errors and to
  hot reload it.

The server starts no program by itself. A `pub` tool call changes
`pubspec.yaml` or `pubspec.lock` as the same shell command does. The rules
for a new package version stay the same.

To turn the server off for you only:

- Claude Code: decline the server when Claude Code asks, or run `/mcp` and
  disable `dart`. To keep it off, add `"disabledMcpjsonServers": ["dart"]`
  to `.claude/settings.local.json`.
- Codex: start Codex with `codex -c mcp_servers.dart.enabled=false`, or put
  `enabled = false` under `[mcp_servers.dart]` in `~/.codex/config.toml`.

To turn it off for all agents, remove the `dart` entry from the two files.

## Governance

The repository follows Kaicho engineering governance 2.2.0. The team and the
project are in `.nakama/repository.toml`. Agents read `AGENTS.md`.
