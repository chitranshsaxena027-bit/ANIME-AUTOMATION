#!/usr/bin/env bash
set -Eeuo pipefail

: "${VIDEO_URL:?VIDEO_URL is required}"
: "${VIDEO_TITLE:?VIDEO_TITLE is required}"

# Treat accidental placeholder text as an omitted optional subtitle URL.
if [[ "${SUBTITLE_URL:-}" == "subtitle_url)" || "${SUBTITLE_URL:-}" == "subtitle_url" ]]; then
  SUBTITLE_URL=""
fi

require_https() {
  case "$1" in
    https://*) ;;
    *) echo "ERROR: URLs must use HTTPS." >&2; exit 1 ;;
  esac
}
require_https "$VIDEO_URL"
if [[ -n "${SUBTITLE_URL:-}" ]]; then require_https "$SUBTITLE_URL"; fi

mkdir -p output/flow-export
INPUT="output/flow-export/source.mp4"
OUTPUT="output/flow-export/final.mp4"
THUMBNAIL="output/flow-export/thumbnail.jpg"
SUBTITLES="output/flow-export/subtitles.srt"

echo "Downloading exported video..."
curl --fail --location --proto '=https' --proto-redir '=https' --silent --show-error \
  --retry 3 --connect-timeout 20 --max-time 900 \
  --max-filesize 500000000 \
  "$VIDEO_URL" --output "$INPUT"

if [[ ! -s "$INPUT" ]]; then
  echo "ERROR: Download returned an empty file." >&2
  exit 1
fi

if ! ffprobe -v error -select_streams v:0 -show_entries stream=codec_type \
  -of csv=p=0 "$INPUT" | grep -q '^video$'; then
  echo "ERROR: Download is not a valid video file. Use a direct MP4 download URL, not a Drive preview page." >&2
  exit 1
fi

DURATION="$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$INPUT")"
if [[ -z "$DURATION" ]] || ! awk -v d="$DURATION" 'BEGIN { exit !(d > 0 && d <= 180) }'; then
  echo "ERROR: Video duration must be greater than 0 and no more than 180 seconds." >&2
  exit 1
fi

HAS_SUBTITLES=false
if [[ -n "${SUBTITLE_URL:-}" ]]; then
  echo "Downloading optional SRT subtitles..."
  curl --fail --location --proto '=https' --proto-redir '=https' --silent --show-error \
    --retry 2 --connect-timeout 20 --max-time 60 \
    --max-filesize 2000000 \
    "$SUBTITLE_URL" --output "$SUBTITLES"
  if [[ ! -s "$SUBTITLES" ]] || ! grep -q -- '-->' "$SUBTITLES"; then
    echo "ERROR: Subtitle file is empty or does not look like an SRT file." >&2
    exit 1
  fi
  HAS_SUBTITLES=true
fi

VIDEO_FILTER="scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,fps=30,setsar=1"
if [[ "$HAS_SUBTITLES" == "true" ]]; then
  VIDEO_FILTER="$VIDEO_FILTER,subtitles=$SUBTITLES:force_style='FontName=DejaVu Sans,FontSize=18,Outline=2,Shadow=1,Alignment=2,MarginV=120'"
fi

echo "Rendering 1080x1920 vertical MP4..."
ffmpeg -hide_banner -y -i "$INPUT" \
  -map 0:v:0 -map '0:a?' \
  -vf "$VIDEO_FILTER" \
  -c:v libx264 -preset veryfast -crf 20 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -movflags +faststart \
  "$OUTPUT"

if [[ ! -s "$OUTPUT" ]]; then
  echo "ERROR: FFmpeg did not produce an output file." >&2
  exit 1
fi

echo "Creating thumbnail..."
ffmpeg -hide_banner -loglevel error -y -ss 1 -i "$OUTPUT" \
  -frames:v 1 -q:v 2 -vf "scale=1080:1920:force_original_aspect_ratio=decrease" "$THUMBNAIL"

node - <<'NODE'
const fs = require("fs");
const { execFileSync } = require("child_process");
const input = "output/flow-export/source.mp4";
const output = "output/flow-export/final.mp4";
const probe = (file) => JSON.parse(execFileSync("ffprobe", [
  "-v", "error", "-show_entries", "format=duration,size:stream=codec_name,width,height",
  "-of", "json", file
], { encoding: "utf8" }));
const metadata = {
  title: process.env.VIDEO_TITLE,
  source: "Google Flow export (user supplied URL)",
  processed_at: new Date().toISOString(),
  subtitles_burned_in: process.env.SUBTITLE_URL ? true : false,
  output: {
    file: "final.mp4",
    thumbnail: "thumbnail.jpg",
    format: "MP4",
    video: "H.264",
    audio: "AAC when source audio exists",
    width: 1080,
    height: 1920,
    fps: 30
  },
  source_probe: probe(input),
  output_probe: probe(output),
  publishing: { status: "not_published", automatic_upload_enabled: false }
};
fs.writeFileSync("output/flow-export/metadata.json", JSON.stringify(metadata, null, 2) + "\n");
NODE

echo "Done. Final video: $OUTPUT"
echo "Thumbnail: $THUMBNAIL"
