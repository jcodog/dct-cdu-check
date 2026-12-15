# Fahrplan und Abnahmetests

[English](../roadmap.md) · **Deutsch** · [Français](../fr/roadmap.md) · [Español](../es/roadmap.md) · [Svenska](../sv/roadmap.md) · [Suomi](../fi/roadmap.md) · [Deutsch (Schweiz)](../de-CH/roadmap.md) · [Afrikaans](../af/roadmap.md)

Diese Prüfungen sind für die Freigabe erforderlich. Ein Teil davon wird durch Testdaten abgedeckt, doch sie belegen nicht das Verhalten mit einem echten Spielstand.

1. **Vom Spielstart bis zur Großanlage.** Öffne Cooling in einem entbehrlichen leeren oder nur luftgekühlten Spielstand. Die Seite soll schnell öffnen und keine nicht vorhandenen Abläufe oder Wasserstufen anzeigen. Gleiche in einem wassergekühlten Spielstand gemeinsame Zuleitungen und unabhängige Leitungen mit der tatsächlichen Verlegung ab. Prüfe an jedem unterstützten Standort den Pfad vom Rack zum Hauptanschluss. Beim Kartenwechsel muss die alte Anlage aus der Ansicht verschwinden.
2. **Störung und Wiederherstellung.** Unterbrich eine Stufe in einer Kopie des Spielstands. Prüfe den richtigen Zweig und die betroffenen Racks. Stelle die Versorgung wieder her und prüfe, dass die Störung verschwindet. Teste eine getrennte Verbindung, einen unbekannten Messwert und einen Knoten mit mehreren Einspeisungen. Unterscheide Druck und Kapazität.
3. **Navigation und Leistung.** Vergleiche erstes Öffnen, erneutes Öffnen, Tab-Wechsel, Aufklappen und Scrollen in einem Startspielstand und einer größeren Anlage. Prüfe Titel und Symbol, genau einen ausgewählten Seitenleisteneintrag, keine doppelten Bedienelemente und keine wiederholten Scans im Hintergrund. Halte vergleichbare Zeiten und Fehler fest. Simulierte Tests zählen nicht als Nachweis im Spiel.
4. **Mehrspieler und Freigabe.** Teste Host und Gast getrennt. Beschreibe, was beide sehen können, ohne fehlende Gastdaten als Gerätefehler auszugeben. Die Versionen bleiben experimentell, bis der aktuelle Build geprüft ist und die Tests im Spiel bestanden sind.
