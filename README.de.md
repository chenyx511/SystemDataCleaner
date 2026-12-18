# Systemdaten-Reiniger

Native macOS-SwiftUI-App zum Freigeben von Speicher, der in den Systemeinstellungen oft unter **Systemdaten** erscheint.

[English](README.md) · [简体中文](README.zh-Hans.md) · [日本語](README.ja.md) · [Français](README.fr.md) · [한국어](README.ko.md) · [Español](README.es.md)

## Änderungen

Siehe [CHANGELOG.de.md](CHANGELOG.de.md). Neu: Simulator-dyld-Cache, Erkennung übergroßer Cursor-/VS-Code-Datenbanken, sicherere Rest-Erkennung und genauere Freigabeanzeige.

## Funktionen

- Scan von Caches, Paketmanager-Caches, KI-Modellen, Entwicklerdateien, Containern/VMs, Application Support, Sandbox-Daten, Snapshots, Papierkorb u. a.
- Risiko-Kennzeichnung: Sicher / Vorsicht / Nur Ansicht
- Apps deinstallieren (in den Papierkorb) und Reste bereinigen
- Erkennung verwaister Reste nach Deinstallationen
- Sprachen: Vereinfachtes Chinesisch, Englisch, Japanisch, Deutsch, Französisch, Koreanisch, Spanisch
- **Standard: Systemsprache**, umschaltbar in der App

## Voraussetzungen

- macOS 14+
- Xcode / Swift 5.9+

## Build & Start

```bash
./scripts/build_app.sh
open dist/系统数据清除器.app
```

## Vollzugriff auf den Speicher

Wenn der Scan zu klein wirkt: **Systemeinstellungen → Datenschutz & Sicherheit → Vollzugriff auf den Speicher**.

## Sicherheit

- Zuerst „Sicher“-Elemente wählen
- „Vorsicht“ kann Chats, Modelle, VMs oder App-Daten löschen
- macOS-Systemdateien werden nicht angefasst
- Summen weichen oft von den Systemeinstellungen ab

## Lizenz

**Personal-Free Commercial-Restricted (PFCR-1.0)** — siehe [LICENSE](LICENSE)

- Persönliche nicht-kommerzielle Nutzung: **kostenlos**
- Kommerzielle Nutzung / kommerzielle Weiterentwicklung: **Genehmigung erforderlich** — siehe [COMMERCIAL.md](COMMERCIAL.md)
