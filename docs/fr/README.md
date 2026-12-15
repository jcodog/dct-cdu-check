# CDU Check

[English](../../README.md) · [Deutsch](../de/README.md) · **Français** · [Español](../es/README.md) · [Svenska](../sv/README.md) · [Suomi](../fi/README.md) · [Deutsch (Schweiz)](../de-CH/README.md) · [Afrikaans](../af/README.md)

CDU Check est un mod de diagnostic du refroidissement en lecture seule pour DataCenter Tycoon, créé par JCoNet LTD. Il vise à rendre lisible le circuit de chaque baie, d'une installation à air de départ à un réseau d'eau ramifié. En cas de panne, la page Cooling doit indiquer quelles baies sont touchées et à quel premier étage la panne est confirmée.

[Versions expérimentales](https://github.com/jcodog/dct-cdu-check/releases) | [Objectifs du mod](design.md) | [Guide et réglages](player-guide.md) | [Feuille de route et vérifications](roadmap.md) | [Guide de maintenance](releases.md)

## État

| Fonction | État |
| --- | --- |
| Page Cooling dans Company > Systems et rapport Ctrl+F4 | Présents dans la version expérimentale |
| Regroupement par circuit d'alimentation, étages et baies dépliables, évacuation affichée seulement si nécessaire | Implémenté et couvert par les jeux de test. À vérifier sur de vraies installations de départ et à eau |
| États des appareils, totaux par baie et localisation des pannes | Implémenté lorsque le jeu fournit les données. Le tracé complet jusqu'au réseau principal et le rétablissement en jeu ne sont pas démontrés |
| Corrections de la sélection latérale, du titre et de l'actualisation | Implémentées. Le rendu en jeu et la réactivité sur les grosses sauvegardes restent à vérifier |
| Hôte, invité et version stable | Non approuvés. L'essai précédent du modérateur portait sur la 0.4.0, pas sur la version actuelle |

Les deux projets sont expérimentaux. Un ZIP publié et des tests automatisés réussis ne prouvent ni le bon fonctionnement en jeu, ni les performances, ni le fonctionnement en multijoueur. La publication sur GitHub ne vaut pas approbation par le catalogue DCT Launcher.
