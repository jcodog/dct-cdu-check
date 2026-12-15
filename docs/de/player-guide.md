# CDU Check verwenden

[English](../player-guide.md) · **Deutsch** · [Français](../fr/player-guide.md) · [Español](../es/player-guide.md) · [Svenska](../sv/player-guide.md) · [Suomi](../fi/player-guide.md) · [Deutsch (Schweiz)](../de-CH/player-guide.md) · [Afrikaans](../af/player-guide.md)

1. Sichere deinen Spielstand. Schließe das Spiel und importiere das Mod-ZIP aus [GitHub Releases](https://github.com/jcodog/dct-cdu-check/releases) in DCT Launcher. Das Manifest setzt DCT ModKit 0.2.1 oder neuer voraus. Verwende nicht die automatisch erzeugten Quellcodearchive.
2. Aktiviere die Mod, starte das Spiel neu und öffne Tab > Company > Systems > Cooling. Wähle eine Versorgungsleitung, um ihre Stufen und Racks zu sehen. Bei langen Pfaden blätterst du mit Previous und Next.
3. Strg+F4 schreibt einen aktuellen Bericht ins Log und zeigt auf Wunsch Störungen an. Ein leeres Feld bedeutet, dass kein Messwert vorliegt. Eine gemessene Null erscheint als 0.0.

## Launcher-Einstellungen

Wähle die Mod unter My mods > Settings in DCT Launcher 0.3.0 oder neuer und starte danach das Spiel neu.

| Einstellung | Standard | Funktion |
| --- | --- | --- |
| Show Cooling in Company | An | Ausschalten, wenn nur der Bericht per Strg+F4 verfügbar sein soll |
| Fault notifications per scan | 3 | Bei 0 nur ins Log schreiben. Gilt für Strg+F4 |
| Panel refresh interval | 1.200 ms | Einen höheren Wert wählen, damit die offene Seite seltener scannt |

Wenn die Seite einen Ladefehler meldet, nutze die angebotene Wiederholung. Für einen Fehlerbericht notiere Mod- und Spielversion, Art des Spielstands, den genauen Klick, den Zeitpunkt und die relevanten Zeilen aus `UE4SS.log`. Füge bei Darstellungs- oder Scrollproblemen ein Bild oder einen kurzen Clip hinzu. Hänge keinen vollständigen Crashdump oder privaten Spielstand an einen öffentlichen Bericht an.
