# Änderungsprotokoll

## 2026-12-18

### Neu
- Xcode-Simulator-dyld-Caches unter `/Library/Developer/CoreSimulator/Caches` werden erkannt (oft als Systemdaten gezählt). Beim Löschen kann ein Admin-Passwort nötig sein.
- Cursor-/VS-Code-UI-Caches, Protokolle, übergroße `state.vscdb`-Datenbanken und DB-Sicherungen werden erkannt.
- Die Übersicht erklärt, dass Systemdaten nicht nur löschbarer Müll sind.
- Mehrsprachige Änderungsprotokolle.

### Behoben
- App-IDs nutzen den vollständigen Pfad, damit gleichnamige Apps in verschiedenen Ordnern nicht kollidieren.
- Group-Container-Reste werden exakt bzw. mit Team-Präfix erkannt, damit Daten anderer Apps nicht gelöscht werden.
- Installierte Apps werden zusätzlich per Spotlight erkannt.
- Überlappende Scan-Pfade werden entdoppelt.
- Scan-Titel folgen der UI-Sprache.
- Beim Deinstallieren wird Speicher im Papierkorb nicht mehr als bereits freigegeben gezählt.

### Hinweise
- Die Systemdaten-Summe in den Systemeinstellungen kann weiter abweichen.
- Vorsicht-Elemente wie Chats, Editor-Datenbanken, SDKs und VM-Daten sind standardmäßig nicht ausgewählt.
