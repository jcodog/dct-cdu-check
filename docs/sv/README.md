# CDU Check

[English](../../README.md) · [Deutsch](../de/README.md) · [Français](../fr/README.md) · [Español](../es/README.md) · **Svenska** · [Suomi](../fi/README.md) · [Deutsch (Schweiz)](../de-CH/README.md) · [Afrikaans](../af/README.md)

CDU Check är en skrivskyddad mod från JCoNet LTD för felsökning av kylningen i DataCenter Tycoon. Målet är att du ska kunna följa kylningen till varje rack, från enkel luftkylning till förgrenade vattensystem. När något slutar fungera ska sidan Cooling visa vilka rack som påverkas och det första steg där ett fel kan beläggas.

[Experimentella utgåvor](https://github.com/jcodog/dct-cdu-check/releases) | [Design](design.md) | [Spelarguide och inställningar](player-guide.md) | [Färdplan och godkännandetester](roadmap.md) | [Underhållsguide](releases.md)

## Status

| Område | Status |
| --- | --- |
| Cooling under Company > Systems och rapport med Ctrl+F4 | Finns i den experimentella versionen |
| Gruppering per matarledning, utfällbara steg och rack samt avlopp endast där det är relevant | Implementerat och testat med testdata. Måste provas i riktiga start- och vattenkylda anläggningar |
| Tillstånd, racksummor och felsökning | Finns där spelet tillhandahåller data. Kompletta vägar från rack till huvudledning och återhämtning efter fel har inte visats i spelet |
| Markering i sidomenyn, rubrik och uppdatering | Åtgärdat. Utseende och svarstid i stora sparfiler återstår att testa |
| Värd, gäst och stabil utgåva | Inte godkänt. Moderatorns tidigare kontroll gällde 0.4.0, inte nuvarande bygge |

Båda moddar är experimentella. En publicerad ZIP och godkända automatiska tester bevisar inte att speltest, prestandatest eller flerspelartest har klarats. GitHub-utgåvor och godkännande i DCT Launchers katalog är separata.
