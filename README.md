# NexLoot

Loot-Council-Addon für WoW Forever. Release auf CurseForge (Projekt 1741453) über GitHub Actions.

Neue Version: alle Dateien (mit `checksums.txt`) auf `main` hochladen, fertig. Die Aktion „Release NexLoot“ prüft, ob alles vollständig ist
und zusammenpasst, und lädt die Version aus `NexLoot.toc` zu CurseForge hoch. Gibt es die Version schon, passiert nichts. Fehlt eine Datei
oder ist eine alt, steht sie unter „Actions“ in der Fehlermeldung; nachreichen, dann läuft es von selbst noch einmal.

Weiter möglich: ein Branch `release/<Version>` oder ein Tag mit der Versionsnummer.
