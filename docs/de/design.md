# Was CDU Check leisten soll

[English](../design.md) · **Deutsch** · [Français](../fr/design.md) · [Español](../es/design.md) · [Svenska](../sv/design.md) · [Suomi](../fi/design.md) · [Deutsch (Schweiz)](../de-CH/design.md) · [Afrikaans](../af/design.md)

CDU Check soll drei Fragen beantworten, ohne dass man jeden Schlauch einzeln verfolgen muss: Welche Racks teilen sich eine Versorgung, wie viel Kühlung benötigen und erhalten sie, und wo tritt zuerst ein Engpass auf? Das soll im leeren Startraum, bei einer kleinen Luftkühlung und in einer größeren Anlage mit gemeinsam genutzten Wasserkomponenten funktionieren.

## Kühlpfade

- Pro tatsächlich verbundener Versorgungsleitung gibt es eine Hauptzeile. Beim Aufklappen erscheinen Zweige, Geräte und Racks. Eine Kryoanlage, die drei Tanks mit 5, 8 und 8 angeschlossenen Racks speist, ergibt beispielsweise eine Leitung mit drei Zweigen.
- Nachgewiesene Verbindungen über Endpunkte, Verteiler und Aufbereitungsgeräte möglichst bis zum Hauptanschluss verfolgen. Gemeinsam genutzte Geräte einmal anzeigen und jedes angeschlossene Rack einmal zählen. Nicht angeschlossene Geräte separat anzeigen.
- Luftkanäle vom Wasserkreislauf der CDU trennen. Die Entwässerung nur dann separat anzeigen, wenn ein Ablauf vorhanden ist oder angeschlossene Geräte ausdrücklich einen benötigen. In einem Startraum mit reiner Luftkühlung gehören weder Wasserzeilen noch Entwässerungsfehler in die Anzeige.

## Messwerte und Störungen

Direkt gemessenen Bedarf, gelieferte Kühlleistung und Kapazität mit Einheiten anzeigen. Den Bedarf nachgeschalteter Racks als Summe kennzeichnen, nicht als Messwert eines Geräts. Druck, Durchfluss und Kühlleistung in kW sind verschiedene Größen. Ein unbekannter Messwert oder eine unbekannte Verbindung ist weder null noch ein nachgewiesener Fehler. Betroffene Racks nennen und die erste Stufe mit belegtem Engpass markieren. Keine Zuleitung als Ursache angeben, wenn ein anderer Pfad den Ausfall ausgleichen könnte.

## Oberfläche und Umfang

Cooling erhält eine eigene Seite unter Company > Systems, passend zur Spieloberfläche, mit Seitenleistensymbol, lesbaren Beschriftungen und aufklappbaren Details. Die Navigation soll schnell bleiben. Bei ausgeblendeter Seite nicht erneut scannen. Daten eines Spielstands dürfen nicht in einem anderen erscheinen. Strg+F4 bleibt als Schnellbericht verfügbar. Die Mod diagnostiziert Probleme. Sie verkabelt nichts um, ändert keine Einstellungen und patcht das Spiel nicht.
