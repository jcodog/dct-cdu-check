# CDU Checkin ylläpito ja paketointi

[English](../releases.md) · [Deutsch](../de/releases.md) · [Français](../fr/releases.md) · [Español](../es/releases.md) · [Svenska](../sv/releases.md) · **Suomi** · [Deutsch (Schweiz)](../de-CH/releases.md) · [Afrikaans](../af/releases.md)

Aja repon juuressa `(cd CduCheck && lua ../tests/systems.lua)`, kun testaat syöttölinjoja. Käytä tarvittaessa paneelin, yhteenvedon ja asetusten testiaineistoa. Luo paikallinen ZIP komennolla `python tools/pack.py --test-release-mode`. Paketointi poistaa dev-test-tilan arkistosta muuttamatta lähdekoodia.

Push main-haaraan ilman CI:n ohittamista tai käsin käynnistetty työnkulku voi julkaista kokeellisen ennakkoversion. Työnkulku pitää tagin, artefaktin ja manifestin versiot samoina, korottaa tarvittaessa korjausversion numeroa ja allekirjoittaa luomansa versiocommitin GitHubissa. Pidä RELEASE_NOTES.md:n ensimmäisellä rivillä selkeä kuvaus Launcherin käyttäjille. Toimita vain Lua-lähdekoodi ja manifesti. Oletusten on toimittava ilman config.json-tiedostoa. Vain dokumentteja muuttavassa commitissa `[skip ci]` estää uuden version ja ZIP-paketin luomisen.

[Modiluettelon osallistumisohjeet](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md)
