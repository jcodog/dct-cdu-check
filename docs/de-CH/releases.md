# CDU Check pflegen und paketieren

[English](../releases.md) · [Deutsch](../de/releases.md) · [Français](../fr/releases.md) · [Español](../es/releases.md) · [Svenska](../sv/releases.md) · [Suomi](../fi/releases.md) · **Deutsch (Schweiz)** · [Afrikaans](../af/releases.md)

Führe im Stammverzeichnis des Repositorys `(cd CduCheck && lua ../tests/systems.lua)` aus, um die Versorgungsleitungen zu testen. Nutze bei entsprechenden Änderungen auch die Testdaten für Panel, Übersicht und Einstellungen. Erzeuge mit `python tools/pack.py --test-release-mode` ein lokales ZIP. Der Packer deaktiviert den Dev-Test-Modus im Archiv, ohne den Quellcode zu ändern.

Pushes auf `main`, bei denen CI nicht übersprungen wird, und manuelle Workflow-Läufe können eine experimentelle Vorabversion veröffentlichen. Der Workflow gleicht die Versionen von Tag, ZIP und Manifest ab, erhöht bei Bedarf die Patch-Version und signiert den erzeugten Versions-Commit auf GitHub. Die erste Zeile in `RELEASE_NOTES.md` soll eine schlichte Beschreibung für Personen, die den Launcher nutzen sein. Liefere nur Lua-Quellcode und das Manifest. Die Standardwerte müssen ohne `config.json` funktionieren. Reine Dokumentations-Commits können mit `[skip ci]` die Erzeugung einer Version und eines ZIPs überspringen.

[Regeln für Beiträge zum Katalog](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md)
