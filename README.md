# Cramé mais Diplômé

Jeu sérieux 2D réalisé avec Godot 4 (GDScript) dans le cadre du projet T3 (BUT2 Informatique, IUT Robert Schuman, Université de Strasbourg). Équipe « Les 3 (trois) Mousquetaires », groupe PET26-T3-F.

## Objectif pédagogique

Sensibiliser les étudiants à la santé mentale et au bien-être étudiant après la crise sanitaire, et leur faire découvrir les difficultés liées à la mobilité et à la migration étudiante. Selon son profil (étudiant natif, résident ou étranger), le joueur subit des contraintes différentes (démarches administratives, argent, fatigue) qu'il doit concilier avec ses études. Le jeu s'adresse principalement aux étudiants de première année du département informatique d'Illkirch.

## Modèle de jeu

Jeu de gestion d'emploi du temps par cartes, sur cinq semaines. Le joueur crée d'abord son personnage, puis il place chaque semaine des cartes d'actions (réviser, faire du sport, sortir entre amis, travailler, faire des démarches...) dans une grille de créneaux de 30 minutes. Chaque carte modifie les caractéristiques du personnage : santé mentale, intelligence, endurance, discipline, motivation et argent. L'objectif est d'arriver au bout des cinq semaines avec son diplôme, sans s'épuiser. Le jeu est équilibré pour qu'aucune stratégie extrême (tout réviser, ne faire que du sport, ne rien faire) ne permette de réussir : il faut alterner travail, repos et argent.

## Captures

| Menu principal | Création du personnage |
| --- | --- |
| ![Menu principal](docs/captures/menu.png) | ![Création du personnage](docs/captures/creation.png) |

| Emploi du temps | Fin de partie |
| --- | --- |
| ![Emploi du temps](docs/captures/edt.png) | ![Fin de partie](docs/captures/fin.png) |

## Comment jouer

1. Menu principal : « Commencer ».
2. Création du personnage : choisir un profil, répartir ses points, puis confirmer. Le profil donne des valeurs de départ et des bonus ou des malus.
3. Emploi du temps : cliquer sur une carte du panneau, puis sur un créneau libre de la grille pour la poser (clic droit ou Échap pour annuler) ; cliquer sur une carte déjà posée pour la retirer. Une carte peut recouvrir une pause ou un cours (un cours recouvert est un cours manqué : deux cours manqués coûtent 1 point d'intelligence). Une même carte ne se pose qu'une fois par jour, et 6 cartes au maximum par semaine (les places des cartes obligatoires encore à placer sont gardées). Les cartes obligatoires (courses chaque semaine, inscription et logement en semaine 1, préfecture pour les étudiants étrangers, chaque semaine à partir de la semaine 2) doivent être placées avant de valider la semaine.
4. Une nuit blanche rapporte de l'intelligence, mais le lendemain matin est perdu : une sieste remplace les cours (le job a le même effet). À chaque validation de semaine, le loyer (60 €) et la fatigue (-1 santé mentale) sont prélevés, et moins de 2 révisions dans la semaine font oublier une partie du cours. Quand l'argent tombe à zéro, un job et un CV deviennent obligatoires. Toutes les valeurs sont dans `DESCRIPTION.md`.
5. À la fin de la cinquième semaine, « Passer les examens » affiche la fin de partie et le score. La partie s'arrête plus tôt si la santé mentale tombe à zéro, ou si tu choisis d'abandonner (bouton sous le bouton de semaine).

La touche F11 active le plein écran.

## Téléchargement

Le jeu est fourni prêt à l'emploi dans le dossier `releases/` du dépôt (clic sur un lien pour télécharger) :

- [CrameMaisDiplome-windows.zip](https://git.unistra.fr/les-3-trois-mousquetaires/pet26-t4-f/-/raw/main/releases/CrameMaisDiplome-windows.zip) : Windows 64 bits, à décompresser puis à lancer.
- [CrameMaisDiplome-linux.zip](https://git.unistra.fr/les-3-trois-mousquetaires/pet26-t4-f/-/raw/main/releases/CrameMaisDiplome-linux.zip) : Linux 64 bits, à décompresser puis à lancer.
- [crame-mais-diplome_1.0_amd64.deb](https://git.unistra.fr/les-3-trois-mousquetaires/pet26-t4-f/-/raw/main/releases/crame-mais-diplome_1.0_amd64.deb) : paquet Debian/Ubuntu (`sudo apt install ./crame-mais-diplome_1.0_amd64.deb`).

Le guide complet est dans `INSTALL.md`.

## Lancer le projet

- Installer Godot 4.7 (rendu « Compatibility ») : https://godotengine.org
- Ouvrir le dossier du projet (fichier `project.godot`) dans Godot, puis appuyer sur F5.
- Des préréglages d'export pour Windows, Linux et macOS sont fournis (menu Projet, Exporter).

## Organisation du dépôt

- `main_menu/` : menu principal et réglages sonores.
- `character_creation/` : création du personnage (voir `DESCRIPTION.md`).
- `cards/` : cartes d'actions, gestionnaire de cartes et calcul de la fin de partie.
- `edt/` : emploi du temps, panneau de cartes et barre d'informations.
- `end_screen/` : écran de fin et score.
- `audio/` et `Design/` : musique, effets sonores, thème graphique et images.

## Équipe

- Erza Lushtaku : responsable d'équipe, logique du jeu et emploi du temps.
- Oleksii Dovbysh : menu principal, création du personnage, sons et thème graphique.
- Mounir Chargui : cartes d'actions, retrait des cartes et écran de fin.

## Documentation

- `DESCRIPTION.md` : objectifs pédagogiques, description du jeu, actions du joueur, informations renvoyées au joueur, création du personnage.
- `CONVENTIONS.md` : conventions de code, de nommage et de travail avec Git.
- `INSTALL.md` : guide d'installation et d'utilisation (Windows, Linux, depuis les sources).
- `tests/` : simulateur de parties automatiques sur le vrai code du jeu (mode d'emploi dans `tests/LISEZMOI.md`).
- `installer/` : scripts pour fabriquer le paquet .deb et l'installateur Windows.
- `LICENSE` et `THIRD_PARTY_NOTICES.txt` : licence du jeu et crédits des composants tiers.

## Développement

Outils : Godot 4.7 (rendu Compatibility), GDScript, Git et GitLab.

### Ajouter une carte

1. Dans Godot, créer une ressource `ActionCard` dans `cards/Data/` (clic droit, Nouvelle ressource).
2. Remplir ses champs : `id`, `title`, premier créneau (`beginnig`), limite de fin (`end_limit`), durée (`duration_hours`, en créneaux de 30 minutes), nombre de placements par semaine (`max_per_week`), semaine d'apparition (`first_week`, `recurring`), caractère obligatoire (`is_mandatory`), profil réservé (`profile`, vide pour tous) et effets (`effect_*`). Le créneau 0 correspond à 8h. Un `name_effect` égal à `sieste` impose une sieste le lendemain.
3. Ajouter le chemin de la carte à la liste `CARD_PATHS` de `edt/Scripts/panel_cartes.gd`.

### Ajouter un profil

1. Créer une ressource `PlayerRole` dans `character_creation/Data/` (valeurs de départ, argent, portrait, description).
2. L'ajouter au tableau `Roles` de la scène `character_creation/UI/character_creation.tscn` (inspecteur).
3. Utiliser son `id` dans le champ `profile` d'une carte pour la réserver à ce profil.

### Modifier les cours

Les cours sont décrits dans la ressource `edt/Scripts/EDTData.tres` (sa classe est dans `EDTData.gd`), modifiable dans l'inspecteur de Godot : un dictionnaire par semaine, avec pour chaque jour (0 = lundi) une liste de cours (`debut` en créneaux, `duree`, `nom`). Chacune des cinq semaines a son propre emploi du temps (clé 0 pour la semaine 1, clé 1 pour la semaine 2, et ainsi de suite). Une semaine sans entrée reprend les cours de la semaine 1.

### Autres points d'entrée

- Règles de fin de partie et score : `cards/Logic/game_result.gd`.
- Effets des buffs et des débuffs sur les cartes : `cards/Logic/action_card.gd` et `edt/Scripts/panel_cartes.gd`. Leurs conditions d'apparition : `character_creation/Data/player.gd`.
- Équilibrage : valeurs des cartes dans `cards/Data/*.tres` ; loyer, fatigue et oubli de révisions dans les constantes de `edt/Scripts/panel_cartes.gd` ; seuils de réussite dans `game_result.gd`.
- Sons : `SoundFX.play_effect()` (autoload) et `MusicPlayer` pour la musique.
- Le personnage créé est enregistré dans `user://created_player.tres`, hors du dépôt.

## Procédure de travail avec Git

Chaque ajout est développé sur sa propre branche, testé dans Godot, puis intégré dans `main` par une merge request relue et approuvée par un autre membre de l'équipe. Les commits sont courts et décrits en français. Les tâches sont suivies dans les issues et le milestone « Livraison finale 18/12/2026 » du GitLab. Les conventions complètes sont dans `CONVENTIONS.md`.

## Licence et crédits

Logiciel sous licence d'utilisation propriétaire : voir le fichier `LICENSE`. Les composants tiers (moteur Godot, sous licence MIT) sont crédités dans `THIRD_PARTY_NOTICES.txt`.
