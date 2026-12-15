# Kehityssuunnitelma ja hyväksymistestit

[English](../roadmap.md) · [Deutsch](../de/roadmap.md) · [Français](../fr/roadmap.md) · [Español](../es/roadmap.md) · [Svenska](../sv/roadmap.md) · **Suomi** · [Deutsch (Schweiz)](../de-CH/roadmap.md) · [Afrikaans](../af/roadmap.md)

Nämä tarkistukset vaaditaan julkaisun hyväksymiseen. Testiaineisto kattaa osan niistä, mutta se ei osoita, miten peli toimii oikeassa tallennuksessa.

1. **Aloituksesta loppupeliin.** Tarkista tyhjässä tai pelkkää ilmajäähdytystä käyttävässä testitallennuksessa, että Cooling aukeaa nopeasti eikä näytä olemattomia viemäreitä tai vesivaiheita. Vertaa vesijäähdytetyssä tallennuksessa jaettuja syöttöjä ja erillisiä linjoja todellisiin kytkentöihin. Tarkista reitti räkistä pääsyöttöön kaikissa tuetuissa sijainneissa. Edellisen kartan asettelun pitää poistua karttaa vaihdettaessa.
2. **Vika ja palautuminen.** Katkaise yksi vaihe tallennuksen kopiossa. Tarkista oikea haara ja vaikutuksen alaiset räkit. Palauta vaihe ja varmista, että vika poistuu. Testaa irrotettu liitos, tuntematon lukema ja monisyöttöinen risteys. Pidä paine ja kapasiteetti erillään.
3. **Navigointi ja suorituskyky.** Vertaa ensimmäistä avausta, uudelleenavausta, välilehtien vaihtoa, rivien avaamista ja vieritystä aloitustallennuksessa sekä suuressa laitoksessa. Tarkista otsikko ja kuvake, vain yksi aktiivinen sivupalkin kohta eikä kaksoispainikkeita tai toistuvia tarkistuksia sivun ollessa piilossa. Kirjaa vertailukelpoiset ajat ja virheet. Simulaatiot eivät korvaa pelissä tehtäviä kokeita.
4. **Moninpeli ja hyväksyntä.** Testaa isäntä ja vieras erikseen. Raportoi, mitä kumpikin näkee. Vieraalta puuttuva mittaustieto ei ole laitevika. Pidä julkaisut kokeellisina, kunnes nykyinen versio on katselmoitu ja pelitestit on läpäisty.
