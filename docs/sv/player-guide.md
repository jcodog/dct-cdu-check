# Använd CDU Check

[English](../player-guide.md) · [Deutsch](../de/player-guide.md) · [Français](../fr/player-guide.md) · [Español](../es/player-guide.md) · **Svenska** · [Suomi](../fi/player-guide.md) · [Deutsch (Schweiz)](../de-CH/player-guide.md) · [Afrikaans](../af/player-guide.md)

1. Säkerhetskopiera sparfilen. Stäng spelet och importera moddens ZIP från [GitHub Releases](https://github.com/jcodog/dct-cdu-check/releases) i DCT Launcher. Manifestet kräver DCT ModKit 0.2.1 eller nyare. Använd inte de automatiskt genererade källkodsarkiven.
2. Aktivera modden, starta om spelet och öppna Tab > Company > Systems > Cooling. Välj en matarledning för att se dess steg och rack. Använd Previous och Next för långa vägar.
3. Tryck Ctrl+F4 för en ny loggrapport och eventuella felaviseringar. Ett tomt fält betyder att värdet saknas. Ett uppmätt nollvärde visas som 0.0.

## Inställningar i startprogrammet

Välj modden under My mods > Settings i DCT Launcher 0.3.0 eller nyare och starta sedan om spelet.

| Inställning | Standard | Användning |
| --- | --- | --- |
| Show Cooling in Company | På | Stäng av för att bara behålla Ctrl+F4-rapporten |
| Fault notifications per scan | 3 | Ange 0 för att enbart logga. Gäller Ctrl+F4 |
| Panel refresh interval | 1 200 ms | Öka för att skanna mer sällan medan sidan är öppen |

Om en sida inte kan laddas, använd alternativet för att försöka igen. Ange mod- och spelversion, typ av sparfil, exakt vad du klickade på, tidpunkt och relevanta rader ur UE4SS.log i felrapporten. Bifoga en bild eller ett kort klipp vid layout- eller rullningsproblem. Lägg inte ut en fullständig kraschdump eller privat sparfil i en offentlig felrapport.
