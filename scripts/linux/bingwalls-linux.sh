#!/usr/bin/env bash
set -euo pipefail

# BingWalls Daily 4K Wallpaper Updater for Linux
# Source API: https://bingwalls.com/developers

REGION="${BINGWALLS_REGION:-en-US}"
SIZE="${BINGWALLS_SIZE:-4k}"   # 4k | 1920 | mobile
SAVE_DIR="${BINGWALLS_DIR:-$HOME/Pictures/BingWalls}"
DRY_RUN=false
NOTIFY=true

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Fetch and apply today's 4K Microsoft Bing wallpaper from bingwalls.com.

Options:
  -r, --region CODE   Bing region code (default: en-US, e.g. de-DE, ja-JP, en-GB)
  -s, --size SIZE     Image size: 4k (default), 1920, mobile
  -o, --output DIR    Download directory (default: ~/Pictures/BingWalls)
  -n, --no-notify     Disable desktop notification via notify-send
      --dry-run       Fetch metadata without downloading or changing wallpaper
  -h, --help          Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -r|--region) REGION="$2"; shift 2 ;;
    -s|--size) SIZE="$2"; shift 2 ;;
    -o|--output) SAVE_DIR="$2"; shift 2 ;;
    -n|--no-notify) NOTIFY=false; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

API_URL="https://bingwalls.com/feed/today.json?region=${REGION}"
JSON_PAYLOAD="$(curl -fsSL "$API_URL")"

parse_json_field() {
  local field="$1"
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$JSON_PAYLOAD" | jq -r ".wallpaper.${field} // empty"
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$JSON_PAYLOAD" | python3 -c "import json,sys; d=json.load(sys.stdin).get('wallpaper',{}); print(d.get('$field') or '')"
  else
    echo "Error: requires either 'jq' or 'python3' to parse JSON." >&2
    exit 1
  fi
}

DATE_STR="$(parse_json_field date)"
TITLE="$(parse_json_field title)"
CREDIT="$(parse_json_field credit)"
PAGE_URL="$(parse_json_field pageUrl)"

case "$SIZE" in
  1920|hd) IMG_URL="$(parse_json_field imageUrl)" ;;
  mobile|portrait) IMG_URL="$(parse_json_field portraitUrl)"; [[ -z "$IMG_URL" ]] && IMG_URL="$(parse_json_field download4kUrl)" ;;
  *) IMG_URL="$(parse_json_field download4kUrl)" ;;
esac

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

set_wallpaper() {
  local img="$1"
  local uri="file://${img}"
  local desktop="${XDG_CURRENT_DESKTOP:-}"

  if [[ "$desktop" == *GNOME* || "$desktop" == *Ubuntu* || "$desktop" == *Cinnamon* ]]; then
    if [[ "$desktop" == *Cinnamon* ]]; then
      gsettings set org.cinnamon.desktop.background picture-uri "$uri"
    else
      gsettings set org.gnome.desktop.background picture-uri "$uri"
      gsettings set org.gnome.desktop.background picture-uri-dark "$uri" || true
    fi
    return 0
  fi

  if [[ "$desktop" == *KDE* || "$desktop" == *Plasma* ]] && command -v plasma-apply-wallpaperimage >/dev/null 2>&1; then
    plasma-apply-wallpaperimage "$img"
    return 0
  fi

  if [[ "$desktop" == *XFCE* ]] && command -v xfconf-query >/dev/null 2>&1; then
    while IFS= read -r prop; do
      xfconf-query -c xfce4-desktop -p "$prop" -s "$img" || true
    done < <(xfconf-query -c xfce4-desktop -l | grep -E 'last-image$' || true)
    return 0
  fi

  if command -v swww >/dev/null 2>&1; then
    swww img "$img" --transition-type fade
    return 0
  fi

  if command -v swaybg >/dev/null 2>&1 && [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
    pkill -x swaybg || true
    nohup swaybg -i "$img" -m fill >/dev/null 2>&1 &
    return 0
  fi

  if command -v feh >/dev/null 2>&1; then
    feh --bg-fill "$img"
    return 0
  fi

  if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.background picture-uri "$uri"
    gsettings set org.gnome.desktop.background picture-uri-dark "$uri" || true
    return 0
  fi

  echo "Downloaded wallpaper to $img, but no supported desktop setter was detected." >&2
  return 1
}

set_wallpaper "$OUT_FILE"

if [[ "$NOTIFY" == true ]] && command -v notify-send >/dev/null 2>&1; then
  notify-send "BingWalls Updated ($REGION)" "${TITLE}${CREDIT:+ — $CREDIT}" -i "$OUT_FILE" || true
fi

echo "Updated wallpaper: ${TITLE} ($OUT_FILE)"
echo "More info: ${PAGE_URL}"
