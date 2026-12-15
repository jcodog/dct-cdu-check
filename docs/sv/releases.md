# Underhåll och paketering av CDU Check

[English](../releases.md) · [Deutsch](../de/releases.md) · [Français](../fr/releases.md) · [Español](../es/releases.md) · **Svenska** · [Suomi](../fi/releases.md) · [Deutsch (Schweiz)](../de-CH/releases.md) · [Afrikaans](../af/releases.md)

Kör `(cd CduCheck && lua ../tests/systems.lua)` från repots rot för att testa matarledningarna. Använd testfallen för panel, översikt och inställningar när de är relevanta. Bygg en lokal ZIP med `python tools/pack.py --test-release-mode`. Paketeraren stänger av dev-test-läget i arkivet utan att ändra källkoden.

Pushar till main där CI inte hoppas över och manuella körningar kan publicera en experimentell förhandsversion. Arbetsflödet samordnar versionerna för tagg, artefakt och manifest, höjer patchversionen vid behov och signerar den genererade versionscommitten på GitHub. Första raden i RELEASE_NOTES.md ska vara en enkel beskrivning för launcheranvändare. Leverera bara Lua-källkod och manifest; standardvärdena måste fungera utan config.json. För ändringar enbart i dokumentationen kan du använda `[skip ci]` för att inte generera en ny version och ZIP.

[Regler för bidrag till katalogen](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md)
