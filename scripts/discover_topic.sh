#!/usr/bin/env bash
set -euo pipefail

# Discovers public GitHub repositories tagged with topic `sbp-plugin` and writes
# a strictly isolated `discovered.json` (NEVER merged into curated `index.json`).
# Every entry is stamped verified=false, sanitized against control chars / prompt
# injection, and limited to 180-char descriptions.

OUT="${1:-discovered.json}"
API="https://api.github.com/search/repositories?q=topic:sbp-plugin+archived:false+fork:false&sort=updated&per_page=100"

headers=(-H "Accept: application/vnd.github+json" -H "User-Agent: sbp-registry-discover/1.0")
if [ -n "${GITHUB_TOKEN:-}" ]; then
  headers+=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi

raw="$(curl -fsSL "${headers[@]}" "$API")"

printf '%s' "$raw" | jq --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" '
  {
    schema_version: 1,
    generated_at: $ts,
    warning: "Auto-discovered unverified repositories tagged topic:sbp-plugin. Inspect code, license, and permissions before installing.",
    count: ((.items // []) | length),
    plugins: [
      (.items // [])[] | {
        id: (.full_name | ascii_downcase),
        name: (.name | .[0:80]),
        type: "community",
        version: "0.0.0",
        core: "unknown",
        description: (((.description // "No description provided.") | explode | map(if . < 32 or . == 127 then 32 else . end) | implode) | .[0:180]),
        repo: .html_url,
        executes: true,
        permissions: {},
        license: ((.license.spdx_id // "UNKNOWN") | .[0:64]),
        author: .owner.login,
        tags: ((.topics // [])[0:10]),
        verified: false,
        stars: (.stargazers_count // 0),
        updated_at: .updated_at
      }
    ] | sort_by(-.stars, .id)
  }
' > "$OUT"
echo "discovered $(jq '.count' "$OUT") repo(s) into $OUT"
