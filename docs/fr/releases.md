# Maintenir et empaqueter CDU Check

[English](../releases.md) · [Deutsch](../de/releases.md) · **Français** · [Español](../es/releases.md) · [Svenska](../sv/releases.md) · [Suomi](../fi/releases.md) · [Deutsch (Schweiz)](../de-CH/releases.md) · [Afrikaans](../af/releases.md)

À la racine du dépôt, exécute `(cd CduCheck && lua ../tests/systems.lua)` pour tester les circuits. Utilise les jeux de test du panneau, de la vue d'ensemble et des réglages pour les changements concernés. Pour produire un ZIP local, exécute `python tools/pack.py --test-release-mode`. L'outil désactive le mode de test développeur dans l'archive sans modifier le code source.

Un push sur `main` sans désactivation de la CI ou une exécution manuelle du workflow peut publier une préversion expérimentale. Le workflow aligne les versions du tag, du ZIP et du manifeste, incrémente le numéro de correctif si nécessaire et signe sur GitHub le commit de version généré. Réserve la première ligne de `RELEASE_NOTES.md` à une description simple pour le lanceur. N'inclus que les sources Lua et le manifeste. Les réglages par défaut doivent fonctionner sans `config.json`. Pour une modification limitée à la documentation, `[skip ci]` évite de générer une version et un ZIP.

[Règles de contribution au catalogue](https://github.com/MajinBarx/DCT-Mods/blob/main/CONTRIBUTING.md)
