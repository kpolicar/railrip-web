# Deploying the landing page

The RailRip landing page is archived at **https://railrip.kpolicar.com**. It
used to be railrip.com.

- `site/` holds exactly what is deployed: the build that was live on
  railrip.com, last updated in April 2026.
  - That build is a Vite bundle under `assets/`. Its source isn't in this repo;
    `app/` + `build.js` is the older single-file version.
  - The look is unchanged. The differences are:
    - a "discontinued" banner at the bottom, linking to this repo
    - the case studies link to oryxbot.kpolicar.com and inkybot.kpolicar.com,
      and the canonical URL is railrip.kpolicar.com
    - no third-party services:
      - Google Fonts is self-hosted under `fonts/`, and Font Awesome under
        `vendor/font-awesome/`.
      - Clerk's key and the demo API (`demo.railrip.com`) point to
        `0.0.0.0:0`, an address browsers refuse to contact. Sign-in and the
        "Try it" demo fail as they already did, but no request leaves the
        browser.
- `archive_patch.py` applies those changes to a build; it's idempotent.
- `selfhost_fonts.py` downloads a font stylesheet and its files once.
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

Cloudflare caches `.js` and `.css` at the edge, so after replacing a file
under the same name, purge the zone's cache: Caching → Configuration → Purge
Everything.

## Redeploy

```sh
npx wrangler login
./deploy/deploy.sh
```

## Discoverability

`robots.txt` welcomes all crawlers (`Content-Signal: search=yes, ai-input=yes`) and points to `sitemap.xml`. `llms.txt` is a Markdown summary for AI agents. `index.html` also carries a canonical URL, Open Graph tags and JSON-LD structured data. All of this is added by `seo_patch.py`. The app renders client-side, so `index.html` also includes a `<noscript>` copy of the rendered page (`noscript.html`, made with `prerender_text.py` from a headless-Chrome DOM dump) for crawlers that don't run JavaScript.
