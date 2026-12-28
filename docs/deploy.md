# Deploy

Genkan is a public site on Cloudflare Workers static assets. The Worker has
no code. It serves the files of `build/site` on two names:

- `https://nakamadevs.com/`
- `https://www.nakamadevs.com/`

The owner asked for a public site on 2026-12-14 (NAK-1445).

## How a deploy runs

The workflow `.github/workflows/deploy.yml` runs on each push to `main`. You
can also start it by hand. It does these steps:

1. `mise run verify`.
2. `mise run deploy:check`: build the public site, install `wrangler` from
   `package-lock.json`, and do a dry run.
3. `wrangler deploy`, only when the two secrets are set.
4. `mise run site:live`: check that each name serves the site.

While a secret is missing, the workflow stops after step 2 with a notice.
It does not fail.

## What is not in this repository

The repository is public. These values stay out of it:

| Value | Where it is |
| --- | --- |
| Cloudflare API token | GitHub Actions secret `CLOUDFLARE_API_TOKEN` |
| Cloudflare account ID | GitHub Actions secret `CLOUDFLARE_ACCOUNT_ID` |

`wrangler.jsonc` holds only the Worker name and the two public names. The
secret scan (`gitleaks`) runs on each commit, on each push, and in CI.

## Owner steps for the first deploy

An agent does not do these steps. It never reads the token.

1. **Make the API token.** In the Cloudflare dashboard, go to the account
   API tokens and select **Create Token**. Use the permission
   **Edit Cloudflare Workers**. Limit the token to the account and to the
   zone `nakamadevs.com`.
2. **Add the two secrets.** Each command asks for the value. Paste it there,
   not in a chat:

   ```sh
   gh secret set CLOUDFLARE_API_TOKEN --repo NakamaDevs/genkan
   gh secret set CLOUDFLARE_ACCOUNT_ID --repo NakamaDevs/genkan
   ```

3. **Free the two names.** The zone has DNS records for `nakamadevs.com` and
   `www` that point to the Namecheap parking page. Delete these two records
   in **DNS > Records**. The deploy makes new records for the Worker. Do not
   change `atode` or the mail records.
4. **Start the deploy.**

   ```sh
   gh workflow run deploy.yml --repo NakamaDevs/genkan
   ```

Not confirmed in the Cloudflare documentation on 2026-12-14:

- that the permission **Edit Cloudflare Workers** is sufficient to attach a
  custom domain. If the deploy fails with a permission error, the error
  names the missing permission;
- that the deploy fails while the old DNS records exist. Step 3 removes the
  doubt.

## Deploy from a computer

```sh
export CLOUDFLARE_API_TOKEN=...   # do not put this in a file of the repository
export CLOUDFLARE_ACCOUNT_ID=...
mise run site:deploy
mise run site:live
```

`mise run deploy:check` needs no login. It proves that the site builds and
that `wrangler` accepts the configuration.

## The deploy tool

`wrangler` is the only Node package. `package.json` pins it to an exact
version, and `package-lock.json` holds the checksum of each of its packages.
The install runs no package script (`npm ci --ignore-scripts`).

To change the version, observe the 7-day quarantine for every package:

```sh
npm install --save-exact --save-dev wrangler@<version> \
  --before=<date 7 days ago> --ignore-scripts
mise run deploy:check
```

## The Atode demo

`pins/atode-demo.yaml` pins the demo by its SHA-256. While the pin is empty,
the build downloads nothing. With a pin, each build downloads the ZIP from
the GitHub releases of Atode, and stops when the SHA-256 is different. The
[Atode spec](specs/atode-site-v1.md#the-demo) has the steps.

## Roll back

Revert the commit on `main` and push. The workflow deploys the older site.
To take the site off the two names, delete the Worker `genkan` in the
Cloudflare dashboard.

## Limits

- Both names serve the same pages. No name redirects to the other.
- A release page leaves out each part that the content does not have. See
  [the content guide](content.md#drafts-and-open-items).
- The workflow deploys every push to `main`. There is no approval step.
