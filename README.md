# System Data Cleaner

Native macOS SwiftUI utility that helps reclaim space commonly counted as **System Data** in System Settings → General → Storage.

[简体中文](README.zh-Hans.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [한국어](README.ko.md) · [Español](README.es.md)

## What’s new

See [CHANGELOG.md](CHANGELOG.md). Latest: simulator dyld cache scan, Cursor/VS Code bloated database detection, safer leftover matching, and more accurate freed-space reporting.

## Features

- Scan caches, package-manager caches, AI models, developer files, containers/VMs, Application Support, sandbox data, local snapshots, Trash, and more
- Risk labels: **Safe** / **Caution** / **View only**
- Uninstall apps (move to Trash) and clean leftovers
- Detect orphan leftovers after uninstalls
- UI languages: Simplified Chinese, English, Japanese, German, French, Korean, Spanish
- Defaults to the **system language**, with an in-app language switcher

## Requirements

- macOS 14 or later
- Xcode / Swift 5.9+

## Build & Run

```bash
./scripts/build_app.sh
open dist/系统数据清除器.app
```

Or:

```bash
swift build -c release
swift run
```

## Full Disk Access

Some folders (Mail, Messages, other apps’ containers) need **System Settings → Privacy & Security → Full Disk Access**. Add the app if scans look incomplete.

## Safety notes

- Prefer **Safe** items first
- **Caution** items may remove chats, models, VM images, or app support data
- macOS system files are never targeted
- Totals will not exactly match System Settings (other users, purgeable space, protected paths)

## License

**Personal-Free Commercial-Restricted (PFCR-1.0)** — see [LICENSE](LICENSE)

- Personal non-commercial use: **free**
- Commercial use / commercial derivative development: **authorization required** — see [COMMERCIAL.md](COMMERCIAL.md)
