# Conventions du projet

Ces conventions sont celles suivies dans le code du projet. Elles sont rédigées pour permettre à d'autres personnes de le poursuivre.

## Nommage

- **Fichiers et dossiers :** minuscules avec des tirets bas (`panel_cartes.gd`, `character_creation/`), sans accent ni espace. Exceptions, qui suivent l'usage de Godot : les scènes (`CardView.tscn`, `EmploieDuTemps.tscn`) et les scripts de classes de données (`EDTData.gd`) sont en PascalCase, les sous-dossiers de ressources ont une majuscule (`Data/`, `Logic/`, `UI/`, `Scenes/`, `Scripts/`, `Design/`), quelques images aussi (`Logo_big.png`), et les fichiers de documentation sont en majuscules (`README.md`, `LICENSE`).
- **Classes (`class_name`) :** PascalCase (`ActionCard`, `CardManager`, `PlayerRole`).
- **Variables, fonctions et signaux :** snake_case (`place_card`, `joueur_modifie`). Les fonctions et variables privées commencent par `_`.
- **Constantes :** majuscules avec tirets bas (`MAX_WEEK`, `NB_CRENEAUX`).
- **Identifiants de ressources (`id`) :** snake_case sans accent (`etudiant_etranger`, `job_weekday`).

## Code

- Indentation par tabulations (réglage par défaut de Godot), encodage UTF-8.
- Typage explicite des variables et des fonctions quand c'est possible (`var joueur: Player`).
- Commentaires en français. Les commentaires de documentation commencent par `##`.
- Les textes affichés au joueur sont en français, avec accents, et au tutoiement.
- Les valeurs d'équilibrage (effets des cartes, seuils de fin de partie) sont de préférence écrites dans les ressources `.tres` ou dans des constantes en haut des scripts, plutôt qu'au milieu du code.

## Git

- Une branche par sujet, une merge request vers `main`, relue et approuvée par un autre membre avant la fusion.
- Un commit par modification logique, avec un message court en français qui dit ce qui change (« Ajout du retrait de carte »).
- On teste dans Godot (F5, parcours complet) avant de pousser.
- Les fichiers générés par Godot (`.godot/`) ne sont jamais commités ; les fichiers `.uid` et `.import` le sont.
