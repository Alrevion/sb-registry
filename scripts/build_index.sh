#!/usr/bin/env bash
set -euo pipefail

# Validates every plugins/*.json (official bare IDs) and plugins/<owner>/<id>.json
# (namespaced community entries) and emits a deterministic index.json.
# Security checks:
#   - bare IDs (without <owner>/) are reserved for verified: true entries
#   - namespaced <owner> must match the GitHub owner in repo URL (anti-impersonation)
#   - executes: true requires declared permissions object and explicit license
#   - every download URL must use https:// and include a 64-hex sha256
# Pure bash + jq (zero Python).

OUT="${1:-index.json}"
VALID_TYPES='["domain-card","connector","verifier","distiller","intake","retention","retriever","surface","pack"]'

files=()
while IFS= read -r line; do
  [ -n "$line" ] && files+=("$line")
done < <(find plugins -type f -name '*.json' | sort)
if [ ${#files[@]} -eq 0 ]; then
  echo "error: no plugins/**/*.json files found" >&2
  exit 1
fi

tmp_list="$(mktemp)"
trap 'rm -f "$tmp_list"' EXIT

seen_ids=""
for f in "${files[@]}"; do
  rel="${f#plugins/}"
  jq -e 'type == "object"' "$f" >/dev/null || { echo "FAIL $f: not a JSON object" >&2; exit 1; }

  for key in id name type version core description repo executes permissions license author tags verified downloads; do
    jq -e --arg k "$key" 'has($k)' "$f" >/dev/null || { echo "FAIL $f: missing field '$key'" >&2; exit 1; }
  done

  id="$(jq -r '.id' "$f")"
  verified="$(jq -r '.verified' "$f")"
  repo="$(jq -r '.repo' "$f")"

  # Check path structure matches id
  expected_rel="${id}.json"
  if [ "$rel" != "$expected_rel" ]; then
    echo "FAIL $f: path 'plugins/$rel' must match id '$expected_rel'" >&2
    exit 1
  fi

  if [[ "$id" == */* ]]; then
    owner="${id%%/*}"
    slug="${id#*/}"
    if [[ "$slug" == */* ]]; then
      echo "FAIL $f: nested namespace '$id' not allowed (use <owner>/<id>)" >&2
      exit 1
    fi
    if ! [[ "$owner" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] || ! [[ "$slug" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
      echo "FAIL $f: invalid namespaced id '$id'" >&2
      exit 1
    fi
    # Anti-impersonation: namespace must match GitHub repo owner (case-insensitive)
    repo_owner="$(printf '%s' "$repo" | sed -E 's#^https://github\.com/([^/]+)/.*#\1#' | tr '[:upper:]' '[:lower:]')"
    if [ "$repo_owner" != "$owner" ]; then
      echo "FAIL $f: namespace '$owner' must match GitHub repo owner '$repo_owner'" >&2
      exit 1
    fi
  else
    if ! [[ "$id" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
      echo "FAIL $f: invalid id '$id' (lowercase alphanumeric + hyphens)" >&2
      exit 1
    fi
    # Reserve bare IDs for official verified entries to prevent squatting
    if [ "$verified" != "true" ]; then
      echo "FAIL $f: bare id '$id' is reserved for verified official entries; use plugins/<github-owner>/$id.json" >&2
      exit 1
    fi
  fi

  case " $seen_ids " in
    *" $id "*) echo "FAIL $f: duplicate id '$id'" >&2; exit 1 ;;
  esac
  seen_ids="$seen_ids $id"

  jq -e --argjson vt "$VALID_TYPES" '(.type as $t | $vt | index($t)) != null' "$f" >/dev/null \
    || { echo "FAIL $f: invalid type" >&2; exit 1; }

  jq -e '(.repo | startswith("https://")) and (.version | test("^[0-9]+\\.[0-9]+\\.[0-9]+$"))' "$f" >/dev/null \
    || { echo "FAIL $f: repo must be https:// and version must be semver" >&2; exit 1; }

  jq -e '(.license | type == "string" and length > 0) and (.permissions | type == "object") and (.downloads | type == "object") and ((.downloads | length) > 0)' "$f" >/dev/null \
    || { echo "FAIL $f: license, permissions object, and non-empty downloads required" >&2; exit 1; }

  # Block unverified executing plugins from silently entering curated index.json
  executes="$(jq -r '.executes' "$f")"
  if [ "$executes" = "true" ] && [ "$verified" != "true" ]; then
    echo "FAIL $f: executing plugins (executes=true) require maintainer review (verified=true) in curated index.json" >&2
    exit 1
  fi

  jq -e '.downloads | to_entries | all((.value.url | startswith("https://")) and (.value.sha256 | test("^[0-9a-fA-F]{64}$")))' "$f" >/dev/null \
    || { echo "FAIL $f: every download must use https:// and a 64-hex sha256" >&2; exit 1; }

  echo "ok   $f"
  jq '
    .description = (((.description // "") | explode | map(if . < 32 or . == 127 then 32 else . end) | implode) | .[0:240])
  ' "$f" >> "$tmp_list"
  printf '\n' >> "$tmp_list"
done

jq -s --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  '{schema_version: 1, generated_at: $ts, count: length, plugins: (sort_by(.id))}' \
  "$tmp_list" > "$OUT"
echo "built $OUT ($(jq '.count' "$OUT") plugins)"
