#!/usr/bin/env bash
# find_beats.sh — detect strong-beat (downbeat) times in an audio file using
# an ffmpeg RMS energy envelope (numpy/librosa hit PermissionError in some
# sandboxes, so this is pure ffmpeg + awk).
#
#   ./find_beats.sh <audio> [min_spacing_s]
# Prints downbeat times in seconds, space-separated. Use these as cut points.
set -euo pipefail
AUDIO="$1"; MINGAP="${2:-2.0}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# 0.1s-frame RMS envelope
ffmpeg -v error -i "$AUDIO" -af \
  "aformat=channel_layouts=mono,asetnsamples=n=2205:p=0,astats=metadata=1:reset=1,ametadata=print:key=lavfi.astats.Overall.RMS_level:file=$TMP/env.txt" \
  -f null - >/dev/null 2>&1

grep 'pts_time:'   "$TMP/env.txt" | sed -E 's/.*pts_time:([0-9.]+).*/\1/'        > "$TMP/t.txt"
grep 'RMS_level='  "$TMP/env.txt" | sed -E 's/.*RMS_level=(-?[0-9.a-z]+).*/\1/'  > "$TMP/r.txt"
paste "$TMP/t.txt" "$TMP/r.txt" | awk -v gap="$MINGAP" '
{ t[NR]=$1; v=$2; if(v=="-inf"||v=="")v=-90; r[NR]=v+0 }
END{
  n=NR; win=4; last=-99; m=0;
  for(i=1;i<=n;i++) m+=r[i]; m/=n;          # mean as threshold
  for(i=1;i<=n;i++){
    lo=i-win; hi=i+win; if(lo<1)lo=1; if(hi>n)hi=n; mx=-999;
    for(j=lo;j<=hi;j++) if(r[j]>mx) mx=r[j];
    if(r[i]==mx && r[i]>m && t[i]-last>gap){ printf "%.2f ", t[i]; last=t[i] }
  }
  print ""
}'
