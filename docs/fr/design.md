# Ce que doit faire CDU Check

[English](../design.md) · [Deutsch](../de/design.md) · **Français** · [Español](../es/design.md) · [Svenska](../sv/design.md) · [Suomi](../fi/design.md) · [Deutsch (Schweiz)](../de-CH/design.md) · [Afrikaans](../af/design.md)

CDU Check doit répondre à trois questions sans obliger à suivre chaque tuyau à la main : quelles baies partagent une alimentation, quelle puissance de refroidissement est demandée et fournie, et où apparaît le premier manque. Le mod doit fonctionner dans une salle de départ vide, sur un petit circuit d'air et dans une grande installation qui partage ses équipements à eau.

## Circuits de refroidissement

- Afficher une ligne principale par circuit réel. La déplier pour voir ses branches, ses appareils et ses baies. Par exemple, une unité cryogénique alimentant trois réservoirs reliés à 5, 8 et 8 baies forme un circuit avec trois branches.
- Suivre les connexions confirmées par les points de raccordement, les collecteurs et les équipements de traitement, jusqu'au réseau principal lorsque c'est possible. Afficher une seule fois chaque équipement partagé et compter chaque baie raccordée une seule fois. Afficher à part les appareils non raccordés.
- Distinguer les conduits d'air du circuit d'eau du CDU. N'afficher l'évacuation séparément que si une évacuation existe ou si un équipement raccordé en a explicitement besoin. Une salle de départ refroidie à l'air ne doit afficher ni ligne d'eau ni défaut d'évacuation.

## Mesures et pannes

Afficher la demande, la puissance fournie et la capacité directement observées, avec leurs unités. Présenter la demande des baies en aval comme un total, non comme une mesure propre à un appareil. La pression, le débit et la puissance de refroidissement en kW sont des mesures distinctes. Une valeur ou une connexion inconnue n'est ni un zéro ni une panne confirmée. Indiquer les baies affectées et le premier étage où un manque est établi. Ne pas mettre une alimentation en cause si un autre chemin peut compenser.

## Interface et périmètre

Donner à Cooling sa propre page dans Company > Systems, dans le style du jeu, avec une icône latérale, des libellés lisibles et des détails dépliables. Garder la navigation réactive, ne pas relancer d'analyse quand la page est masquée et ne pas mélanger les données de sauvegardes différentes. Ctrl+F4 reste disponible pour un rapport rapide. Le mod pose un diagnostic. Il ne recâble pas les appareils, ne modifie pas les réglages et n'applique aucun patch au jeu.
