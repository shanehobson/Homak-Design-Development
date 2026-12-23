#!/usr/bin/env bash
#
# Creates the project posters in src/assets/projects/ from the walkthroughs in
# public/videos/. Run it after adding or re-cutting a video.
# Requires: ffmpeg, magick, cwebp.
#
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
videos="$root/public/videos"
out="$root/src/assets/projects"

for tool in ffmpeg magick cwebp; do
  command -v "$tool" >/dev/null || { echo "error: $tool not found on PATH" >&2; exit 1; }
done

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# video|poster name|timestamp in seconds. Each timestamp is picked by eye to
# show the product at its best, so check it again if a video is re-cut.
# BKB & Co. is not listed because its poster is a hand-picked homepage image.
posters=(
  "zaera.mp4|zaera|72.5"
  "max-mani.mp4|max-manicure|22.5"
  "nightingale.mp4|nightingale-nails|22.6"
  "science-of-dance.mp4|science-of-dance|1"
  "odyssey.mp4|odyssey|43.3"
  "vault.mp4|vault|75"
  "lumina-model-academy.mp4|lumina-model-academy|1"
  "hobson-electric.mp4|hobson-electric|5.31"
)

for entry in "${posters[@]}"; do
  IFS='|' read -r file name at <<< "$entry"
  ffmpeg -nostdin -loglevel error -y -ss "$at" -i "$videos/$file" -frames:v 1 "$tmp/$name.png"
  magick "$tmp/$name.png" -resize "1600x>" -strip "$tmp/$name-small.png"
  cwebp -quiet -q 85 "$tmp/$name-small.png" -o "$out/$name.webp"
  echo "  $name.webp"
done
