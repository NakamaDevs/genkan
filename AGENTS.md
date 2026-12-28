# Repository agent guide

Start with the local mirror of Kaicho engineering governance. Inspect the linked Linear issue, affected implementation, tests, CI, release path, and risk before editing. Follow research → plan → implement and work through a PR into protected `main`.

Run the narrow changed-stack check, then `mise run verify`. Organization gates use the dependency-free `python scripts/nakama_governance.py` CLI so the same commands run on Windows, macOS, and Linux. Never place credentials in prompts, fixtures, logs, commits, or PR text. Run the staged and history secret scans, keep findings redacted, and revoke suspected leaks before history cleanup. Use the repository review skill on the final diff. Before merge, use `$resolve-pr-review-threads` to classify every unresolved finding, fix valid issues, reply with evidence, resolve addressed threads, verify none remain, and post a PR summary. Route approval through `.github/CODEOWNERS`; only the named lead administrator may bypass the review-only ruleset, and only in `pull_request` mode after all other gates pass.

Use the team and project in `.nakama/repository.toml`, following Kaicho
`governance/organization.md`. New branches use
`<type>/<TEAM>-123-short-description` for people and agents. Documentation
belongs to its owning team; DOC is reserved for future repurposing.

For v2.1, use Kaicho delivery profiles: solo work does not require a PR.
Every delivered commit includes a Linear reference in its body. Record actual
validation and repair missing links without rewriting published history.

## Genkan

- Genkan (玄関, the entrance of a house) is the NakamaDevs company website:
  static pages, built with Dart, Jaspr, and shadcn_jaspr. The spec is
  `docs/specs/site-v1.md`.
- The repository is public. CI runs on GitHub-hosted runners, not on the
  NakamaDevs self-hosted fleet. The owner decided this on 2026-12-12. Put
  no secret, no private address, and no unapproved personal detail in the
  repository, its issues, or its commit messages.
- All words and links are Markdown files in `content/`, with metadata at the
  top. `docs/content.md` gives the rules. The views in `lib/src/site.dart`
  hold only the labels of fixed buttons.
- Do not invent a role, a bio, a photo, or a contact address for a person. A
  missing part stays missing, and the build lists it as an open item.
- `draft: true` in the metadata marks a text that is not final. The build
  prints it as an open item. An open item never stops a build.
- The site is public (owner decision, 2026-12-14). Each push to `main`
  deploys it. `docs/deploy.md` gives the steps. A release page leaves out
  each part that the content does not have.
- Never put a token, an account ID, or a personal email address in the
  repository. Cloudflare values are GitHub Actions secrets.
- The pages load one script, `web/theme.js`, for the color switch and the
  live frames of the demo on the product page. They load
  no other script, no font, and no file from another host. The tests
  enforce this. The one exception is the pinned demo at
  `/projects/atode/demo/`: it can load its own scripts, from the same
  host only. `docs/specs/atode-site-v1.md` gives the rules.
- The facts about Atode come from `NakamaDevs/atode`. Do not promise a
  platform or a feature that has no release. Use only pictures of the
  current UI.
- A text for a visitor has two files: one in `content/` and one in
  `content/es/`. Change both. A word of the page itself is in `_Words` in
  `lib/src/site.dart`, for each language. Do not add analytics or a form without an owner
  decision.
- Run the build and the tests through mise. The Tailwind CLI comes from
  `mise.toml`, not from Node.
- Every mise task is thin: one command, or a list of other tasks.
- The tests use the synthetic site in `test/fixtures/complete`. Do not put
  real people or real addresses in it.
