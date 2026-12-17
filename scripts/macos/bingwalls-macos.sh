#!/usr/bin/env bash
set -euo pipefail

# BingWalls Daily 4K Wallpaper Updater for macOS
# Source API: https://bingwalls.com/developers

REGION="${BINGWALLS_REGION:-en-US}"
SIZE="${BINGWALLS_SIZE:-4k}"   # 4k | 1920
SAVE_DIR="${BINGWALLS_DIR:-$HOME/Pictures/BingWalls}"
DRY_RUN=false

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Fetch and apply today's 4K Microsoft Bing wallpaper across macOS desktops.

Options:
  -r, --region CODE   Bing region code (default: en-US, e.g. de-DE, ja-JP, en-GB)
  -s, --size SIZE     Image size: 4k (default) or 1920
  -o, --output DIR    Download directory (default: ~/Pictures/BingWalls)
      --dry-run       Fetch metadata without downloading or changing wallpaper
  -h, --help          Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -r|--region) REGION="$2"; shift 2 ;;
    -s|--size) SIZE="$2"; shift 2 ;;
    -o|--output) SAVE_DIR="$2"; shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

API_URL="https://bingwalls.com/feed/today.json?region=${REGION}"
JSON_PAYLOAD="$(curl -fsSL "$API_URL")"

parse_field() {
  local field="$1"
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$JSON_PAYLOAD" | jq -r ".wallpaper.${field} // empty"
  else
    BWF="$field" BWJ="$JSON_PAYLOAD" osascript -l JavaScript <<'JXA'
const env = $.NSProcessInfo.processInfo.environment;
const raw = ObjC.unwrap(env.objectForKey("BWJ"));
const key = ObjC.unwrap(env.objectForKey("BWF"));
const data = JSON.parse(raw);
const val = (data.wallpaper && data.wallpaper[key]) || "";
val;
JXA
  fi
}

DATE_STR="$(parse_field date)"
TITLE="$(parse_field title)"
CREDIT="$(parse_field credit)"
PAGE_URL="$(parse_field pageUrl)"

if [[ "$SIZE" == "1920" || "$SIZE" == "hd" ]]; then
  IMG_URL="$(parse_field imageUrl)"
else
  IMG_URL="$(parse_field download4kUrl)"
fi

if [[ -z "$IMG_URL" || -z "$DATE_STR" ]]; then
  echo "Failed to parse wallpaper payload from $API_URL" >&2
  exit 1
fi

OUT_FILE="${SAVE_DIR}/bing-${DATE_STR}-${REGION}-${SIZE}.jpg"

if [[ "$DRY_RUN" == true ]]; then
  echo "[dry-run] Region : $REGION"
  echo "[dry-run] Date   : $DATE_STR"
  echo "[dry-run] Title  : $TITLE"
  echo "[dry-run] Credit : $CREDIT"
  echo "[dry-run] Image  : $IMG_URL"
  echo "[dry-run] Page   : $PAGE_URL"
  echo "[dry-run] Target : $OUT_FILE"
  exit 0
fi

mkdir -p "$SAVE_DIR"
curl -fsSL "$IMG_URL" -o "$OUT_FILE"

osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"${OUT_FILE}\""

echo "Updated macOS wallpaper: ${TITLE} ($OUT_FILE)"
echo "More info: ${PAGE_URL}"
