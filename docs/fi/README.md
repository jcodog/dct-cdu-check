# CDU Check

[English](../../README.md) · [Deutsch](../de/README.md) · [Français](../fr/README.md) · [Español](../es/README.md) · [Svenska](../sv/README.md) · **Suomi** · [Deutsch (Schweiz)](../de-CH/README.md) · [Afrikaans](../af/README.md)

CDU Check on JCoNet LTD:n DataCenter Tycooniin tekemä jäähdytyksen vianmääritysmodi, joka ei muuta pelin tietoja. Tavoitteena on näyttää kunkin räkin jäähdytysreitti yksinkertaisesta ilmajäähdytyksestä haarautuvaan vesijärjestelmään. Vikatilanteessa Cooling-sivun tulee näyttää, mihin räkkeihin vika vaikuttaa ja missä vaiheessa ongelma voidaan ensimmäisen kerran todentaa.

[Kokeelliset julkaisut](https://github.com/jcodog/dct-cdu-check/releases) | [Suunnitelma](design.md) | [Pelaajan opas ja asetukset](player-guide.md) | [Kehityssuunnitelma ja hyväksymistestit](roadmap.md) | [Ylläpitäjän opas](releases.md)

## Tila

| Osa-alue | Tila |
| --- | --- |
| Cooling-sivu kohdassa Company > Systems ja Ctrl+F4-raportti | Käytössä kokeellisessa versiossa |
| Ryhmittely syöttölinjoittain, avattavat vaiheet ja räkit sekä viemäröinti vain tarvittaessa | Toteutettu ja testattu testiaineistolla. Tarkistettava oikeissa aloitus- ja vesijäähdytyskokoonpanoissa |
| Laitetilat, räkkien yhteismäärät ja vian paikannus | Toteutettu pelin tarjoamien tietojen osalta. Koko reitti räkistä pääsyöttöön ja viasta palautuminen ovat vielä todentamatta pelissä |
| Sivupalkin valinta, otsikko ja päivitys | Korjattu. Ulkoasu pelissä ja käytön sujuvuus suurissa tallennuksissa ovat vielä tarkistamatta |
| Isäntä, vieras ja vakaa julkaisu | Ei hyväksytty. Moderaattorin aiempi tarkistus koski versiota 0.4.0, ei nykyistä versiota |

Molemmat modit ovat kokeellisia. Julkaistu ZIP ja läpäistyt automaattitestit eivät osoita, että pelituntuma, suorituskyky tai moninpeli olisi testattu onnistuneesti. GitHub-julkaisu ja DCT Launcherin luettelohyväksyntä ovat eri asioita.
