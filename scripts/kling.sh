#!/usr/bin/env bash
# kling.sh — Kling image-to-video via pure bash + openssl JWT (no python).
# Reads KLING_AK / KLING_SK from env.
#   ./kling.sh submit <img> "<prompt>" [model] [duration]   -> prints JSON incl. task_id
#   ./kling.sh poll   <task_id>                              -> prints JSON (task_status, url)
# Prompt must contain NO double quotes. Download result videos with curl --noproxy '*'.
set -euo pipefail
AK="${KLING_AK:?}"; SK="${KLING_SK:?}"
BASE="https://api-beijing.klingai.com"

b64u(){ openssl base64 -A | tr '+/' '-_' | tr -d '='; }
jwt(){
  local now h p sig; now=$(date +%s)
  h=$(printf '%s' '{"alg":"HS256","typ":"JWT"}' | b64u)
  p=$(printf '%s' "{\"iss\":\"$AK\",\"exp\":$((now+1800)),\"nbf\":$((now-5))}" | b64u)
  sig=$(printf '%s' "$h.$p" | openssl dgst -sha256 -hmac "$SK" -binary | b64u)
  printf '%s.%s.%s' "$h" "$p" "$sig"
}
submit(){
  local img="$1" prompt="$2" model="${3:-kling-v1-6}" dur="${4:-5}" b64 body
  b64=$(openssl base64 -A -in "$img")
  body="$(mktemp)"
  printf '{"model_name":"%s","image":"%s","prompt":"%s","mode":"std","cfg_scale":0.5,"duration":"%s"}' \
    "$model" "$b64" "$prompt" "$dur" > "$body"
  curl -sS --noproxy '*' --connect-timeout 40 "$BASE/v1/videos/image2video" \
    -H "Authorization: Bearer $(jwt)" -H "Content-Type: application/json" -d @"$body"
  rm -f "$body"
}
poll(){ curl -sS --noproxy '*' "$BASE/v1/videos/image2video/$1" -H "Authorization: Bearer $(jwt)"; }

cmd="$1"; shift; "$cmd" "$@"
