# Onderhou en verpak CDU Check

[English](../releases.md) · [Deutsch](../de/releases.md) · [Français](../fr/releases.md) · [Español](../es/releases.md) · [Svenska](../sv/releases.md) · [Suomi](../fi/releases.md) · [Deutsch (Schweiz)](../de-CH/releases.md) · **Afrikaans**

Voer `(cd CduCheck && lua ../tests/systems.lua)` vanuit die wortel van die repo uit om die toevoerlyne te toets. Gebruik die paneel-, oorsig- en instellingstoetse waar dit ter sake is. Bou ’n plaaslike ZIP met `python tools/pack.py --test-release-mode`. Die verpakkingsprogram skakel die dev-test-modus in die argief af sonder om die bronkode te wysig.

Pushes na main waar CI nie oorgeslaan word nie, en handmatige lopies, kan ’n eksperimentele voorvrystelling publiseer. Die werkvloei hou die merker-, ZIP- en manifesweergawes in pas, verhoog die pleisterweergawe wanneer nodig en onderteken die gegenereerde weergawe-commit op GitHub. Hou die eerste reël van RELEASE_NOTES.md ’n eenvoudige beskrywing vir Launcher-gebruikers. Lewer net Lua-bronkode en die manifes. Verstekinstellings moet sonder config.json werk. Gebruik `[skip ci]` in ’n commit met slegs dokumentasieveranderings om die nuwe weergawe en ZIP oor te slaan.

[Reëls vir bydraes tot die katalogus](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md)
