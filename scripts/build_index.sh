#!/usr/bin/env bash
set -euo pipefail

# Validates every plugins/*.json manifest and emits a deterministic index.json.
# Pure bash + jq (zero Python).

OUT="${1:-index.json}"
VALID_TYPES='["domain-card","connector","verifier","distiller","intake","retention","retriever","surface","pack"]'

shopt -s nullglob
files=(plugins/*.json)
if [ ${#files[@]} -eq 0 ]; then
  echo "error: no plugins/*.json files found" >&2
  exit 1
fi

tmp_list="$(mktemp)"
trap 'rm -f "$tmp_list"' EXIT

seen_ids=""
for f in "${files[@]}"; do
  base="$(basename "$f" .json)"
  jq -e 'type == "object"' "$f" >/dev/null || { echo "FAIL $f: not a JSON object" >&2; exit 1; }

  # Required fields
  for key in id name type version core description repo executes permissions license author tags verified downloads; do
    jq -e --arg k "$key" 'has($k)' "$f" >/dev/null || { echo "FAIL $f: missing field '$key'" >&2; exit 1; }
  done

  id="$(jq -r '.id' "$f")"
  if [ "$id" != "$base" ]; then
    echo "FAIL $f: id '$id' must match filename '$base.json'" >&2
    exit 1
  fi
  if ! [[ "$id" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
    echo "FAIL $f: invalid id '$id' (lowercase alphanumeric + hyphens)" >&2
    exit 1
  fi
  case " $seen_ids " in
    *" $id "*) echo "FAIL $f: duplicate id '$id'" >&2; exit 1 ;;
  esac
  seen_ids="$seen_ids $id"

  jq -e --argjson vt "$VALID_TYPES" '(.type as $t | $vt | index($t)) != null' "$f" >/dev/null \
    || { echo "FAIL $f: invalid type" >&2; exit 1; }

  jq -e '(.repo | startswith("https://")) and (.version | test("^[0-9]+\\.[0-9]+\\.[0-9]+$"))' "$f" >/dev/null \
    || { echo "FAIL $f: repo must be https:// and version must be semver" >&2; exit 1; }

  jq -e '(.permissions | type == "object") and (.downloads | type == "object") and ((.downloads | length) > 0)' "$f" >/dev/null \
    || { echo "FAIL $f: permissions object and non-empty downloads required" >&2; exit 1; }

  jq -e '.downloads | to_entries | all((.value.url | startswith("https://")) and (.value.sha256 | test("^[0-9a-fA-F]{64}$")))' "$f" >/dev/null \
    || { echo "FAIL $f: every download must use https:// and a 64-hex sha256" >&2; exit 1; }

  echo "ok   $f"
  cat "$f" >> "$tmp_list"
  printf '\n' >> "$tmp_list"
done

jq -s --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  '{schema_version: 1, generated_at: $ts, count: length, plugins: (sort_by(.id))}' \
  "$tmp_list" > "$OUT"
echo "built $OUT ($(jq '.count' "$OUT") plugins)"
