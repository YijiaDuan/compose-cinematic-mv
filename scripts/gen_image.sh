#!/usr/bin/env bash
# gen_image.sh — Seedream 4.0 text-to-image via Volcengine Ark (curl only).
# Reads ARK_API_KEY from env. Saves a JPEG. Run several in the background to
# parallelize (Seedream allows concurrent requests).
#
#   ./gen_image.sh "<prompt>" <out.jpeg> [size]
# size default 1536x2048 (vertical 3:4). Prompt must contain NO double quotes.
set -euo pipefail
PROMPT="$1"; OUT="$2"; SIZE="${3:-1536x2048}"
: "${ARK_API_KEY:?set ARK_API_KEY}"
EP="https://ark.cn-beijing.volces.com/api/v3/images/generations"
MODEL="doubao-seedream-4-0-250828"

body="{\"model\":\"$MODEL\",\"prompt\":\"$PROMPT\",\"size\":\"$SIZE\",\"response_format\":\"url\",\"watermark\":false}"
resp="$(curl -sS --connect-timeout 40 "$EP" \
  -H "Authorization: Bearer ${ARK_API_KEY}" -H "Content-Type: application/json" -d "$body")"
url="$(printf '%s' "$resp" | grep -oE 'https?://[^"]+' | head -1)"
if [ -z "$url" ]; then echo "FAIL $OUT: $(printf '%s' "$resp" | head -c 200)" >&2; exit 1; fi
# CDN download must bypass the local proxy (MITM cert / wrong route otherwise)
curl -sS --noproxy '*' -o "$OUT" "$url" || curl -sS -o "$OUT" "$url"
echo "$OUT ($(wc -c < "$OUT") bytes)"
