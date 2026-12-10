#!/usr/bin/env bash
# Publish the RailRip landing page to the R2 bucket "railrip", served at
# https://railrip.kpolicar.com.
#
#   npx wrangler login      # once (or export CLOUDFLARE_API_TOKEN with R2 edit rights)
#   ./deploy/deploy.sh
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
node "$here/deploy-r2.mjs" upload railrip "$here/site" --changed --delete
