# Changelog

## 2026-12-18

### Added
- Scan Xcode simulator dyld caches under `/Library/Developer/CoreSimulator/Caches` (often counted as System Data). Admin permission may be requested when deleting.
- Scan Cursor / VS Code UI caches, logs, oversized `state.vscdb` databases, and database backups.
- System Data explanation on the overview page: not everything in that category is junk.
- Multilingual changelog files.

### Fixed
- App list IDs now use the full path, so identically named apps in different folders no longer collide.
- Group Container leftover matching is exact / team-prefixed, avoiding accidental deletion of other apps’ data.
- Installed-app detection also uses Spotlight, reducing false “uninstall leftover” hits for apps outside `/Applications`.
- Overlapping scan paths are de-duplicated so selected size is not double-counted.
- Scan item titles follow the selected UI language.
- Uninstalling an app no longer reports Trash-held space as already freed.

### Notes
- System Data totals in System Settings will still differ from this app (protected paths, user documents inside app containers, missing Full Disk Access).
- Caution items such as chat files, editor databases, SDKs, and VM data are never selected by default.
