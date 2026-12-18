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

## Télécharger et lancer le jeu

Clique sur le lien de ton ordinateur : le téléchargement démarre tout seul. (Il faut être connecté à ton compte du GitLab de l'université.) Le jeu fonctionne sans Internet, se joue à la souris, et la touche F11 active le plein écran.

### Windows

1. **[Télécharger le jeu pour Windows](https://git.unistra.fr/les-3-trois-mousquetaires/pet26-t4-f/-/raw/main/releases/CrameMaisDiplome-windows.zip)**
2. Fais un clic droit sur le fichier téléchargé, puis **Extraire tout**.
3. Ouvre le dossier obtenu et double-clique sur **CrameMaisDiplome.exe**. Ne déplace pas le fichier `.pck` : il doit rester à côté.

Si Windows affiche « Windows a protégé votre ordinateur » : clique sur **Informations complémentaires**, puis **Exécuter quand même**.

### Linux

1. **[Télécharger le jeu pour Linux](https://git.unistra.fr/les-3-trois-mousquetaires/pet26-t4-f/-/raw/main/releases/CrameMaisDiplome-linux.zip)**
2. Ouvre un terminal dans le dossier où le fichier a été téléchargé (clic droit dans le dossier, puis **Ouvrir dans un terminal**).
3. Colle ces lignes (elles décompressent le jeu et le lancent) :

```
python3 -m zipfile -e CrameMaisDiplome-linux.zip crame
cd crame
chmod +x CrameMaisDiplome.x86_64 && ./CrameMaisDiplome.x86_64
```

Le clic droit « Extraire ici » ne marche pas sur tous les ordinateurs (il manque parfois le gestionnaire d'archives), c'est pourquoi on passe par le terminal.

Autre possibilité (Ubuntu, Debian) : **[télécharger le paquet .deb](https://git.unistra.fr/les-3-trois-mousquetaires/pet26-t4-f/-/raw/main/releases/crame-mais-diplome_1.0_amd64.deb)**, double-clique dessus et clique sur **Installer**. Le jeu apparaît ensuite dans le menu des applications, sous le nom « Cramé mais Diplômé ».

### Mac

1. **[Télécharger le jeu pour Mac](https://git.unistra.fr/les-3-trois-mousquetaires/pet26-t4-f/-/raw/main/releases/crame_mais_diplome.dmg)**
2. Double-clique sur le fichier `.dmg`, puis lance « Cramé mais Diplômé ».
3. Si le Mac refuse de l'ouvrir : fais un clic droit sur le jeu, puis **Ouvrir**, puis **Ouvrir** encore.

Le détail de l'installation est dans [INSTALL.md](INSTALL.md).

## Comment jouer

Tu es un étudiant sur **5 semaines**. Chaque semaine, tu poses des cartes (réviser, faire du sport, travailler, faire tes démarches...) dans ton emploi du temps. Ton but : **être diplômé sans t'épuiser**, avec un budget serré.

### Commencer

1. Menu principal : **Commencer**.
2. Choisis ton profil, répartis tes 5 points, puis clique sur **Créer le personnage**. Tu pars avec 300 €.

| Profil | Santé mentale | Intelligence | Endurance | Discipline | Motivation |
|---|---:|---:|---:|---:|---:|
| Étudiant natif | 8 | 5 | 5 | 5 | 5 |
| Étudiant étranger | 5 | 8 | 5 | 5 | 8 |
| Étudiant résident | 6 | 4 | 5 | 4 | 4 |

Chaque profil a ses propres contraintes : par exemple, l'étudiant étranger doit faire des démarches à la préfecture à partir de la semaine 2.

### Jouer une semaine

- Clique sur une carte du panneau de gauche, puis sur **Placer**, puis sur un créneau libre de la grille (lundi à vendredi). Clic droit ou Échap pour annuler. Clique sur une carte posée pour la retirer.
- Les cases bleues sont tes **cours**. Une carte posée sur un cours te le fait manquer, et ça coûte de l'intelligence.
- Une même carte ne se pose qu'**une fois par jour**, et tu as **6 cartes maximum par semaine**.
- Les **cartes obligatoires** (courses, démarches selon ton profil...) se placent avant de valider la semaine.
- Une **nuit blanche** rapporte de l'intelligence, mais le lendemain matin est perdu (sieste). Elle est refusée le vendredi.
- Clique sur **Valider la semaine** quand tu as fini. Le loyer (60 €) est payé, la fatigue coûte 1 point de santé mentale, et moins de 2 révisions dans la semaine font oublier une partie du cours. Quand l'argent tombe à zéro, un job et un CV deviennent obligatoires.

Les effets de chaque carte sont affichés sur la carte, et toutes les valeurs sont dans `DESCRIPTION.md`. Chaque caractéristique reste entre 0 et 10.

### Comment ça se termine

Après la semaine 5, clique sur **Passer les examens** :

- **Diplômé serein** : intelligence d'au moins 6 et santé mentale d'au moins 6.
- **Diplômé épuisé** : intelligence d'au moins 6, mais santé mentale plus basse.
- **Échec académique** : intelligence inférieure à 6.
- **Abandon** : santé mentale à zéro, ou bouton « Abandonner la partie ».

### Conseils

- Alterne travail et repos : tout réviser t'épuise, ne rien faire te fait échouer.
- Révise au moins 2 fois par semaine, et surveille ton argent.
- Le sport et les repas maison font remonter la santé mentale.

Si tu traverses une période difficile, parles-en à une personne de confiance ou au service de santé de ton établissement.

## Équipe

- Erza Lushtaku : responsable d'équipe, logique du jeu et emploi du temps.
- Oleksii Dovbysh : menu principal, création du personnage, sons et thème graphique.
- Mounir Chargui : cartes d'actions, retrait des cartes et écran de fin.

## Documentation

- `DESCRIPTION.md` : objectifs pédagogiques, description du jeu, actions du joueur, informations renvoyées au joueur, création du personnage.
- `INSTALL.md` : guide d'installation et d'utilisation (Windows, Linux, depuis les sources).
- `DEVELOPPEMENT.md` : guide du développeur (lancer depuis Godot, organisation du dépôt, ajouter une carte ou un profil, procédure Git).
- `CONVENTIONS.md` : conventions de code, de nommage et de travail avec Git.
- `tests/` : simulateur de parties automatiques sur le vrai code du jeu (mode d'emploi dans `tests/README.md`).
- `installer/` : scripts pour fabriquer le paquet .deb et l'installateur Windows.
- `LICENSE` et `THIRD_PARTY_NOTICES.txt` : licence du jeu et crédits des composants tiers.

## Développement

Outils : Godot 4.7 (rendu Compatibility), GDScript, Git et GitLab. Les tâches sont suivies dans les tickets et le jalon « Livraison finale 18/12/2026 » du GitLab. Pour ouvrir le projet, lancer Godot sur `project.godot` puis appuyer sur F5.

Le détail (organisation du dépôt, ajouter une carte ou un profil, modifier les cours, équilibrage, procédure de travail avec Git) est dans `DEVELOPPEMENT.md`.

## Licence et crédits

Logiciel sous licence d'utilisation propriétaire : voir le fichier `LICENSE`. Les composants tiers (moteur Godot, sous licence MIT) sont crédités dans `THIRD_PARTY_NOTICES.txt`.
