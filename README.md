# BingWalls Daily 4K Wallpaper — Scripts, API & RSS Feeds

Lightweight, zero-dependency desktop wallpaper updaters and developer examples powered by the free, edge-cached **[BingWalls Public API & RSS Feeds](https://bingwalls.com/developers)**.

Automatically set today's **4K Microsoft Bing Wallpaper** on **Linux** (GNOME, KDE Plasma, XFCE, Sway/Wayland, X11/`feh`), **macOS**, and **Windows**, or subscribe via RSS 2.0 across **15 regions**.

- 🌐 **Website & Archive (since 2021):** [bingwalls.com](https://bingwalls.com/)
- 📖 **API & RSS Documentation:** [bingwalls.com/developers](https://bingwalls.com/developers)
- 📡 **RSS 2.0 Feed:** [bingwalls.com/feed.xml](https://bingwalls.com/feed.xml)
- 📱 **Mobile Apps:** [iOS App Store](https://apps.apple.com/us/app/daily-bing-wallpaper-auto-4k/id1478314524) &bull; [Android Google Play](https://play.google.com/store/apps/details?id=com.pk.bingwallpaper&hl=en)

---

## One-Liner Quick Start

Download today's 4K US wallpaper directly without parsing JSON:

```bash
curl -fsSL -L "https://bingwalls.com/feed/today.jpg?region=en-US&size=4k" -o "$HOME/Pictures/bing-today.jpg"
```

Supported `size` query parameters: `4k` (3840×2160), `1920`, `thumb` (400px), `mobile` (1080×1920).

---

## Desktop Auto-Updater Scripts

### 1. Linux (GNOME, KDE, XFCE, Sway, `swww`, `feh`)

```bash
chmod +x scripts/linux/bingwalls-linux.sh
./scripts/linux/bingwalls-linux.sh --region en-US --size 4k
```

Preview without modifying your desktop:

```bash
./scripts/linux/bingwalls-linux.sh --dry-run
```

**Auto-run daily with `systemd --user`:**

```bash
mkdir -p ~/.local/bin ~/.config/systemd/user
cp scripts/linux/bingwalls-linux.sh ~/.local/bin/
cp scripts/linux/bingwalls.service scripts/linux/bingwalls.timer ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now bingwalls.timer
```

---

### 2. macOS

```bash
chmod +x scripts/macos/bingwalls-macos.sh
./scripts/macos/bingwalls-macos.sh --region en-US --size 4k
```

**Auto-run daily at 08:00 with `launchd`:**

```bash
mkdir -p ~/.local/bin ~/Library/LaunchAgents
cp scripts/macos/bingwalls-macos.sh ~/.local/bin/
sed "s|__HOME__|$HOME|g" scripts/macos/com.bingwalls.daily.plist > ~/Library/LaunchAgents/com.bingwalls.daily.plist
launchctl load ~/Library/LaunchAgents/com.bingwalls.daily.plist
```

---

### 3. Windows (PowerShell 5.1 / 7+)

```powershell
.\scripts\windows\bingwalls-windows.ps1 -Region en-US -Size 4k
```

Preview without setting wallpaper:

```powershell
.\scripts\windows\bingwalls-windows.ps1 -DryRun
```

Schedule daily via **Task Scheduler** using:
- Program/script: `powershell.exe`
- Arguments: `-NoProfile -ExecutionPolicy Bypass -File "C:\path\to\bingwalls-windows.ps1" -Region en-US`

---

### 4. Python 3 CLI (Standard Library Only)

Download today's or up to the last 30 days of 4K wallpapers and print their stories & credits:

```bash
python3 scripts/python/bingwalls_fetch.py --region ja-JP --limit 5 --size 4k
```

Print raw JSON:

```bash
python3 scripts/python/bingwalls_fetch.py --region en-US --limit 3 --json
```

---

## Free Public JSON & RSS Endpoints (No API Key)

| Endpoint | Purpose | Example |
| :--- | :--- | :--- |
| `GET /feed/wallpapers.json` | Latest 1–30 wallpapers + stories (`CORS *`) | [en-US (14 days)](https://bingwalls.com/feed/wallpapers.json?region=en-US&limit=14) |
| `GET /feed/today.json` | Today's single wallpaper metadata | [Today (en-US)](https://bingwalls.com/feed/today.json?region=en-US) |
| `GET /feed/today.jpg` | `302` redirect to today's JPEG (`4k`/`1920`/`mobile`) | [Today 4K JPG](https://bingwalls.com/feed/today.jpg?region=en-US&size=4k) |
| `GET /feed.xml` | Standard RSS 2.0 + Media RSS feed | [feed.xml](https://bingwalls.com/feed.xml) |
| `GET /feed/{country}.xml` | Country-specific RSS 2.0 feed | [germany.xml](https://bingwalls.com/feed/germany.xml) |

Full payload schema and examples: **[bingwalls.com/developers](https://bingwalls.com/developers)**.

---

## Supported Regions (15)

| Country | `region` Code | JSON Feed | RSS 2.0 Feed |
| :--- | :--- | :--- | :--- |
| 🌐 Worldwide | `en-WS` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=en-WS) | `/feed/worldwide.xml` |
| 🇦🇺 Australia | `en-AU` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=en-AU) | `/feed/australia.xml` |
| 🇧🇷 Brazil | `pt-BR` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=pt-BR) | `/feed/brazil.xml` |
| 🇨🇦 Canada | `en-CA` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=en-CA) | `/feed/canada.xml` |
| 🇨🇳 China | `zh-CN` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=zh-CN) | `/feed/china.xml` |
| 🇫🇷 France | `fr-FR` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=fr-FR) | `/feed/france.xml` |
| 🇩🇪 Germany | `de-DE` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=de-DE) | `/feed/germany.xml` |
| 🇮🇳 India | `en-IN` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=en-IN) | `/feed/india.xml` |
| 🇮🇹 Italy | `it-IT` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=it-IT) | `/feed/italy.xml` |
| 🇯🇵 Japan | `ja-JP` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=ja-JP) | `/feed/japan.xml` |
| 🇳🇿 New Zealand | `en-NZ` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=en-NZ) | `/feed/new-zealand.xml` |
| 🇪🇸 Spain | `es-ES` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=es-ES) | `/feed/spain.xml` |
| 🇬🇧 United Kingdom | `en-GB` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=en-GB) | `/feed/united-kingdom.xml` |
| 🇺🇸 United States | `en-US` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=en-US) | `/feed/united-states.xml` |
| 🇸🇬 Singapore | `en-SG` | [JSON](https://bingwalls.com/feed/wallpapers.json?region=en-SG) | `/feed/singapore.xml` |

---

## License & Attribution

Scripts in this repository are MIT-licensed ([LICENSE](LICENSE)). All wallpaper images remain the property of their respective copyright holders via Microsoft Bing; photographer credits are included in every API and RSS response.
