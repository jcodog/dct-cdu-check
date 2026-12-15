# Vad CDU Check ska göra

[English](../design.md) · [Deutsch](../de/design.md) · [Français](../fr/design.md) · [Español](../es/design.md) · **Svenska** · [Suomi](../fi/design.md) · [Deutsch (Schweiz)](../de-CH/design.md) · [Afrikaans](../af/design.md)

CDU Check ska visa vilka rack som delar matning, hur mycket kylning som behövs och levereras samt var underskottet först uppstår. Det ska fungera i ett tomt startrum, en liten luftkrets och en större anläggning med gemensam vattenutrustning.

## Kylvägar

- Visa en huvudrad per verklig matarledning. Fäll ut raden för att se grenar, utrustning och rack. En kryoanläggning som matar tre tankar anslutna till 5, 8 och 8 rack är en matarledning med tre grenar.
- Följ bekräftade anslutningar via ändpunkter, fördelare och behandlingsutrustning tillbaka till huvudledningen där det går. Visa delad utrustning en gång och räkna varje anslutet rack en gång. Visa oansluten utrustning separat.
- Skilj luftkanaler från CDU:ns vattenkrets. Visa avlopp separat endast om ett avlopp finns eller ansluten utrustning uttryckligen kräver det. Ett startrum med enbart luftkylning ska inte visa vattenrader eller avloppsfel.

## Mätvärden och fel

Visa observerat behov, leverans och kapacitet med enheter. Märk summan för rack längre ned i systemet som en totalsiffra, inte som utrustningens eget värde. Tryck, flöde och kyleffekt i kW är olika värden. Okända värden eller länkar är varken noll eller bekräftade fel. Visa vilka rack som påverkas och peka ut det första steget där ett underskott kan beläggas. Skyll inte på en matning om en annan väg kan kompensera.

## Gränssnitt och avgränsning

Ge Cooling en egen sida under Company > Systems som passar spelets gränssnitt, med en ikon i sidomenyn, tydliga etiketter och utfällbara detaljer. Håll navigeringen snabb, undvik skanning när sidan är dold och håll data från olika sparfiler åtskilda. Ctrl+F4 ger fortfarande en snabb rapport. Modden diagnostiserar fel; den kopplar inte om utrustning, ändrar inga inställningar och patchar inte spelet.
