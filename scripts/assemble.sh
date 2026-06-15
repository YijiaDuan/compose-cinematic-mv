#!/usr/bin/env bash
# assemble.sh — beat-synced assembler. Each shot is a (clip, in-point, duration)
# window; the cumulative durations are the timeline cut points, which you set to
# the downbeats from find_beats.sh so cuts ride the music.
#
#   plan.tsv lines:  <clipfile>\t<inpoint_s>\t<duration_s>   (in shot order)
#   ./assemble.sh plan.tsv <music.mp3> <out.mp4>
#
# Normalize quiet music first:  ffmpeg -i in.mp3 -af loudnorm=I=-16:TP=-1.5 norm.mp3
set -euo pipefail
PLAN="$1"; MUSIC="$2"; OUT="$3"

first=$(head -1 "$PLAN" | cut -f1)
read W H < <(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 "$first" | tr ',' ' ')

inputs=(); filters=""; i=0; total=0
while IFS=$'\t' read -r f inp d; do
  [ -z "$f" ] && continue
  inputs+=(-i "$f")
  filters+="[${i}:v]trim=start=${inp}:duration=${d},setpts=PTS-STARTPTS,scale=${W}:${H}:force_original_aspect_ratio=decrease,pad=${W}:${H}:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=30[v${i}];"
  total=$(echo "$total + $d" | bc)
  i=$((i+1))
done < "$PLAN"
n=$i
cat=""; for ((k=0;k<n;k++)); do cat+="[v${k}]"; done
cat+="concat=n=${n}:v=1:a=0[vout]"
fadest=$(echo "$total - 2.0" | bc)
amap="[${n}:a]atrim=0:${total},asetpts=PTS-STARTPTS,afade=t=out:st=${fadest}:d=2.0[aout]"

ffmpeg -y -loglevel error "${inputs[@]}" -i "$MUSIC" \
  -filter_complex "${filters}${cat};${amap}" \
  -map "[vout]" -map "[aout]" \
  -c:v libx264 -pix_fmt yuv420p -r 30 -c:a aac -b:a 192k -shortest "$OUT"
echo "wrote $OUT  ${n} shots  total≈${total}s"
