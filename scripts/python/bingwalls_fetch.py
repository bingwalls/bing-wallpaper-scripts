#!/usr/bin/env python3
"""
BingWalls Daily 4K Wallpaper Fetcher (Standard Library Only).
Source API: https://bingwalls.com/developers
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
import sys
import urllib.parse
import urllib.request

BASE_URL = "https://bingwalls.com"


def fetch_feed(region: str, limit: int) -> dict:
    params = urllib.parse.urlencode({"region": region, "limit": limit})
    url = f"{BASE_URL}/feed/wallpapers.json?{params}"
    req = urllib.request.Request(url, headers={"User-Agent": "bingwalls-cli/1.0"})
    with urllib.request.urlopen(req, timeout=20) as resp:
        return json.load(resp)


def download_file(url: str, dest: Path) -> None:
    req = urllib.request.Request(url, headers={"User-Agent": "bingwalls-cli/1.0"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        dest.write_bytes(resp.read())


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Fetch daily 4K Bing wallpapers and stories from bingwalls.com."
    )
    parser.add_argument("-r", "--region", default="en-US", help="Region code (default: en-US)")
    parser.add_argument("-l", "--limit", type=int, default=1, help="Number of days 1-30 (default: 1)")
    parser.add_argument(
        "-s",
        "--size",
        choices=("4k", "1920", "thumb", "mobile"),
        default="4k",
        help="Image variant to download (default: 4k)",
    )
    parser.add_argument(
        "-o",
        "--output-dir",
        type=Path,
        default=Path.home() / "Pictures" / "BingWalls",
        help="Directory for downloaded wallpapers",
    )
    parser.add_argument("--json", action="store_true", help="Print raw feed JSON and exit")
    parser.add_argument("--dry-run", action="store_true", help="Show items without downloading")
    args = parser.parse_args()

    limit = max(1, min(30, args.limit))
    data = fetch_feed(args.region, limit)

    if args.json:
        print(json.dumps(data, indent=2, ensure_ascii=False))
        return 0

    wallpapers = data.get("wallpapers", [])
    if not wallpapers:
        print("No wallpapers found.", file=sys.stderr)
        return 1

    if not args.dry_run:
        args.output_dir.mkdir(parents=True, exist_ok=True)

    size_key_map = {
        "4k": "download4kUrl",
        "1920": "imageUrl",
        "thumb": "thumbUrl",
        "mobile": "portraitUrl",
    }

    for wp in wallpapers:
        url = wp.get(size_key_map[args.size]) or wp.get("download4kUrl")
        filename = f"bing-{wp['date']}-{data['region']}-{args.size}.jpg"
        dest = args.output_dir / filename

        print(f"{wp['dateFormatted']} | {wp['title']}")
        if wp.get("credit"):
            print(f"  Credit : {wp['credit']}")
        if wp.get("description"):
            print(f"  Story  : {wp['description']}")
        print(f"  Page   : {wp['pageUrl']}")

        if args.dry_run:
            print(f"  [dry-run] Would save {url} -> {dest}")
        elif dest.exists():
            print(f"  [skip] Already exists: {dest}")
        else:
            download_file(url, dest)
            print(f"  Saved  : {dest}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
