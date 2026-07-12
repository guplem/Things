#!/usr/bin/env bash
# Rewrites the "hosting" section of firebase.json so the same repo can deploy
# to any number of Firebase Hosting sites without hardcoding them in git.
#
# Usage (from the things/ directory):
#   ./deploy/generate-hosting-config.sh                 # no argument: keep the config as-is (deploys to the project's default site)
#   ./deploy/generate-hosting-config.sh "site-a,site-b" # one hosting entry per site id
set -euo pipefail

SITES="${1:-}"
if [ -z "$SITES" ]; then
    echo "📌 No hosting sites given. Keeping firebase.json as-is (project default site)."
    exit 0
fi

TEMPLATE=$(jq '.hosting | if type == "array" then .[0] else . end | del(.site)' firebase.json)
jq --argjson template "$TEMPLATE" --arg sites "$SITES" \
  '.hosting = ($sites | split(",") | map(. as $site | $template + {site: $site}))' \
  firebase.json > firebase.json.tmp
mv firebase.json.tmp firebase.json
echo "✅ firebase.json now deploys to: $SITES"
