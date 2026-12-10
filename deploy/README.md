# Deploying the landing page

The RailRip landing page is served at **https://railrip.kpolicar.com**. It used
to be railrip.com.

- `site/` holds exactly what is deployed: the build that was live on
  railrip.com, last updated in April 2026. Only its links changed: the case
  studies now point to oryxbot.kpolicar.com and inkybot.kpolicar.com, and the
  canonical URL is railrip.kpolicar.com.
  - That build is a Vite bundle under `assets/`. Its source isn't in this repo;
    `app/` + `build.js` is the older single-file version.
  - Sign-in is gone. Clerk's production keys only work on railrip.com.
- `deploy.sh` uploads `site/`.
- `deploy-r2.mjs` is a dependency-free uploader that uses the Cloudflare API.
  It authenticates with `npx wrangler login` or `CLOUDFLARE_API_TOKEN`.

## Hosting

The site is a Cloudflare R2 bucket named `railrip`, on R2's free tier. The
bucket is attached as a custom domain, `railrip.kpolicar.com`, in the
kpolicar.com zone.

The site is a single-page app, so one URL rewrite rule in the zone sends every
page path to `index.html`. It is under Rules → Transform Rules → URL Rewrite,
and oryxbot.kpolicar.com shares it:

| Rule | When | Rewrite path to |
|---|---|---|
| SPA routing (oryxbot, railrip) | `http.host in {"oryxbot.kpolicar.com" "railrip.kpolicar.com"} and not starts_with(http.request.uri.path, "/assets/") and not http.request.uri.path contains "."` | `/index.html` |

## Redeploy

```sh
npx wrangler login
./deploy/deploy.sh
```
