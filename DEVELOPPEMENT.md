# Guide du développeur

Ce document s'adresse à l'équipe de développement. Le guide du joueur est dans le `README.md`.

## Lancer le projet depuis Godot

- Installer Godot 4.7 (rendu « Compatibility ») : https://godotengine.org
- Ouvrir le dossier du projet (fichier `project.godot`) dans Godot, puis appuyer sur F5.
- Des préréglages d'export pour Windows, Linux et macOS sont fournis (menu Projet, Exporter).

## Organisation du dépôt

- `main_menu/` : menu principal et réglages sonores.
- `character_creation/` : création du personnage (voir `DESCRIPTION.md`).
- `cards/` : cartes d'actions, gestionnaire de cartes et calcul de la fin de partie.
- `edt/` : emploi du temps, panneau de cartes et barre d'informations.
- `end_screen/` : écran de fin et score.
- `audio/` et `design/` : musique, effets sonores, thème graphique et images.

## Développer et modifier le jeu

Outils : Godot 4.7 (rendu Compatibility), GDScript, Git et GitLab.

### Ajouter une carte

1. Dans Godot, créer une ressource `ActionCard` dans `cards/data/` (clic droit, Nouvelle ressource).
2. Remplir ses champs : `id`, `title`, premier créneau (`beginnig`), limite de fin (`end_limit`), durée (`duration_hours`, en créneaux de 30 minutes), nombre de placements par semaine (`max_per_week`), semaine d'apparition (`first_week`, `recurring`), caractère obligatoire (`is_mandatory`), profil réservé (`profile`, vide pour tous) et effets (`effect_*`). Le créneau 0 correspond à 8h. Un `name_effect` égal à `sieste` impose une sieste le lendemain.
3. Ajouter le chemin de la carte à la liste `CARD_PATHS` de `edt/scripts/panel_cartes.gd`.

### Ajouter un profil

1. Créer une ressource `PlayerRole` dans `character_creation/data/` (valeurs de départ, argent, portrait, description).
2. L'ajouter au tableau `Roles` de la scène `character_creation/ui/character_creation.tscn` (inspecteur).
3. Utiliser son `id` dans le champ `profile` d'une carte pour la réserver à ce profil.

### Modifier les cours

Les cours sont décrits dans la ressource `edt/scripts/edt_data.tres` (sa classe est dans `edt_data.gd`), modifiable dans l'inspecteur de Godot : un dictionnaire par semaine, avec pour chaque jour (0 = lundi) une liste de cours (`debut` en créneaux, `duree`, `nom`). Chacune des cinq semaines a son propre emploi du temps (clé 0 pour la semaine 1, clé 1 pour la semaine 2, et ainsi de suite). Une semaine sans entrée reprend les cours de la semaine 1.

### Autres points d'entrée

- Règles de fin de partie et score : `cards/logic/game_result.gd`.
- Effets des buffs et des débuffs sur les cartes : `cards/logic/action_card.gd` et `edt/scripts/panel_cartes.gd`. Leurs conditions d'apparition : `character_creation/data/player.gd`.
- Équilibrage : valeurs des cartes dans `cards/data/*.tres` ; loyer, fatigue et oubli de révisions dans les constantes de `edt/scripts/panel_cartes.gd` ; seuils de réussite dans `game_result.gd`.
- Sons : `SoundFX.play_effect()` (autoload) et `MusicPlayer` pour la musique.
- Le personnage créé est enregistré dans `user://created_player.tres`, hors du dépôt.

## Procédure de travail avec Git

Chaque ajout est développé sur sa propre branche, testé dans Godot, puis intégré dans `main` par une merge request relue et approuvée par un autre membre de l'équipe. Les commits sont courts et décrits en français. Les tâches sont suivies dans les issues et le milestone « Livraison finale 18/12/2026 » du GitLab. Les conventions complètes sont dans `CONVENTIONS.md`.

## Tests automatiques

Un simulateur de parties automatiques sur le vrai code du jeu est fourni dans `tests/` (mode d'emploi dans `tests/README.md`).
