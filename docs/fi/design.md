# Mitä CDU Checkin on tarkoitus tehdä

[English](../design.md) · [Deutsch](../de/design.md) · [Français](../fr/design.md) · [Español](../es/design.md) · [Svenska](../sv/design.md) · **Suomi** · [Deutsch (Schweiz)](../de-CH/design.md) · [Afrikaans](../af/design.md)

CDU Checkin tulee kertoa, mitkä räkit käyttävät samaa syöttöä, kuinka paljon jäähdytystä tarvitaan ja toimitetaan sekä missä vajaus näkyy ensimmäisen kerran. Sen tulee toimia tyhjässä aloitushuoneessa, pienessä ilmakanavistossa ja suuressa laitoksessa, jossa käytetään yhteisiä vesilaitteita.

## Jäähdytysreitit

- Näytä yksi päärivi kutakin todellista syöttölinjaa kohti. Rivin voi avata haarojen, laitteiden ja räkkien tarkastelua varten. Yksi kryolaitos, joka syöttää kolmea säiliötä, joihin on kytketty 5, 8 ja 8 räkkiä, muodostaa yhden syöttölinjan, jossa on kolme haaraa.
- Seuraa varmennettuja liitoksia päätepisteiden, jakotukkien ja käsittelylaitteiden kautta pääsyöttöön asti, jos mahdollista. Näytä yhteinen laite kerran ja laske kukin liitetty räkki kerran. Näytä kytkemättömät laitteet erikseen.
- Erota ilmakanavat CDU:n vesikierrosta. Näytä viemäröinti erillään vain, jos viemäri on olemassa tai liitetty laite nimenomaisesti tarvitsee sen. Pelkkää ilmajäähdytystä käyttävässä aloitushuoneessa ei saa näkyä vesirivejä tai viemärivikoja.

## Mittaukset ja viat

Näytä havaitut tarve-, toimitus- ja kapasiteettiarvot yksiköineen. Merkitse linjan varrella olevien räkkien yhteenlaskettu tarve summaksi, ei yksittäisen laitteen lukemaksi. Paine, virtaus ja jäähdytysteho kilowatteina ovat eri mitta-arvoja. Tuntematon lukema tai liitos ei tarkoita nollaa eikä todennettua vikaa. Kerro, mihin räkkeihin vika vaikuttaa, ja osoita ensimmäinen vaihe, jossa vajaus voidaan todentaa. Älä syytä yhtä syöttöä, jos toinen reitti voi korvata sen.

## Käyttöliittymä ja rajaus

Cooling saa oman pelin tyylisen sivun kohtaan Company > Systems, kuvakkeen sivupalkkiin, selkeät otsikot ja avattavat lisätiedot. Navigoinnin pitää pysyä sujuvana. Älä skannaa sivun ollessa piilossa tai siirrä tietoja tallennuksesta toiseen. Ctrl+F4 antaa edelleen pikaraportin. Modi etsii vikoja, mutta ei kytke laitteita uudelleen, muuta asetuksia eikä paikkaa pelin koodia.
