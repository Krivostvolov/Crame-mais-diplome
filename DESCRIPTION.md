# Cramé mais Diplômé : description du jeu

Cramé mais Diplômé est un jeu sérieux 2D, en français, qui se joue seul sur cinq semaines de vie étudiante. Cette page décrit les objectifs pédagogiques, le type de jeu, les actions du joueur et les informations que le jeu lui renvoie. La partie sur la création du personnage se trouve plus bas.

## Objectifs pédagogiques

Parmi les objectifs du cahier des charges, nous en avons retenu quatre :

1. **Sensibiliser à la santé mentale et au bien-être des étudiants.** La santé mentale est une jauge que le joueur doit protéger : elle baisse avec le travail, les démarches, la fatigue et le manque d'argent, et la partie s'arrête si elle tombe à zéro.
2. **Faire découvrir les difficultés liées à la mobilité et à la migration étudiante.** Le profil d'étudiant étranger commence avec d'autres valeurs et doit faire une démarche obligatoire à la préfecture en semaine 2, qui coûte beaucoup de santé mentale et prend la place de plusieurs cours.
3. **Montrer l'effet de la précarité financière.** Un loyer de 60 € est prélevé chaque semaine. Quand l'argent tombe à zéro, un job devient obligatoire et les repas à la maison et les sorties sont bloqués.
4. **Faire comprendre qu'il faut arbitrer entre réussite scolaire et bien-être.** Chaque carte a un gain et un coût : réviser fait progresser l'intelligence mais fatigue, le ménage et les sorties soulagent le moral mais coûtent de l'intelligence, une nuit blanche rapporte beaucoup mais fait sécher les cours du lendemain.

## Description du jeu

**Genre :** jeu sérieux de gestion d'emploi du temps par cartes, au tour par tour (un tour = une semaine), dans un décor de vie étudiante.

**Déroulement :** menu principal, création du personnage, puis cinq semaines à organiser. Chaque semaine, le joueur place des cartes d'actions dans une grille de 5 jours (du lundi au vendredi) découpée en créneaux de 30 minutes, de 8h à 23h, autour des cours déjà inscrits. Quand tout est placé, il valide la semaine. À la fin de la cinquième semaine, il passe les examens et la partie se termine.

**Personnage :** trois profils (étudiant natif, étranger ou résident) avec cinq caractéristiques (santé mentale, intelligence, endurance, discipline, motivation) et de l'argent. Certaines valeurs débloquent des bonus ou des malus : une forte discipline réduit de 1 chaque perte de santé mentale, une forte motivation augmente de 1 chaque gain d'intelligence, et leurs contraires font l'inverse.

**Cartes :** réviser, faire du sport, sortir entre amis, repas maison, faire le ménage, job, nuit blanche, et des cartes obligatoires (inscription, chercher un logement, aller à la préfecture pour les étudiants étrangers). Chaque carte a des horaires autorisés, une durée, un nombre de placements par semaine et des effets sur les caractéristiques. Après une nuit blanche, une sieste remplace les cours du lendemain matin.

**Règles de la grille :** les cours ne se suppriment pas. Les cartes normales se placent seulement sur les créneaux libres (pause du midi, début de matinée, soirée), et une même carte ne se pose qu'une fois par jour. Seules les démarches obligatoires (inscription, logement, préfecture) peuvent recouvrir un cours : deux cours manqués dans la semaine coûtent 1 point d'intelligence. Une nuit blanche est impossible le vendredi. Le lendemain d'une nuit blanche, la sieste remplace les cours du matin (toute la journée pour une personne fragile, jusqu'au deuxième cours pour une personne endurante).

**Règles de la semaine :** à chaque nouvelle semaine, le loyer de 60 € est prélevé et la fatigue coûte 1 point de santé mentale. Moins de 2 révisions dans la semaine fait oublier une partie du cours (-1 intelligence). Si l'argent tombe à zéro, un job devient obligatoire et les repas et les sorties sont bloqués. Une personne épuisée (santé mentale à 2 ou moins) perd 1 point sur toutes ses caractéristiques chaque semaine. Pour être diplômé, il faut finir avec au moins 6 en intelligence ; avec au moins 6 en santé mentale, la fin est « sereine ».

**Valeurs des cartes :**

| Carte | Durée | Par semaine | Effets |
|---|---:|---:|---|
| Réviser | 3 h | 5 | santé mentale -2, intelligence +2, discipline +2 |
| Sport | 1 h | 2 | santé mentale +2, endurance +1, motivation +1 |
| Sortir entre amis | 3 h | 2 | santé mentale +2, intelligence -1, argent -10 € |
| Repas maison | 1 h | 5 | santé mentale +1, motivation +1, argent -10 € |
| Ménage | 2 h | 1 | santé mentale +1, intelligence -1, motivation -1 |
| Job | 4 h | 2 | santé mentale -2, motivation -1, argent +70 € |
| Nuit blanche | 1 h | 1 | intelligence +3, motivation +2 (puis sieste : santé mentale -2, discipline -1, motivation -2) |
| Inscription (semaine 1) | 1 h | 1 | santé mentale -1 |
| Logement (semaine 1) | 2 h | 1 | santé mentale -1 |
| Préfecture (étranger, semaine 2) | 4 h 30 | 1 | santé mentale -4 |

**Fins :** abandon (santé mentale à zéro), échec académique, diplômé épuisé, diplômé serein. Un score permet de comparer les parties.

## Actions du joueur

- **Créer son personnage :** choisir un profil, répartir les points sur les caractéristiques, puis confirmer.
- **Placer une carte :** cliquer sur une carte du panneau, puis sur le créneau de départ dans la grille (l'aperçu est vert si la carte peut être posée, rouge sinon). Clic droit ou Échap pour annuler.
- **Retirer une carte :** cliquer sur une carte posée dans la grille. Ses effets sont annulés et elle redevient disponible (sauf la sieste, qui est automatique).
- **Valider la semaine :** cliquer sur le bouton de validation, possible quand les cartes obligatoires sont placées. À la dernière semaine, le bouton devient « Passer les examens ».
- **Lire les effets actifs :** survoler la zone des buffs et débuffs de la barre du haut.
- **Régler le son :** musique et effets sonores depuis les paramètres du menu principal.
- **Plein écran :** touche F11 pendant la partie.
- **Rejouer :** bouton de l'écran de fin, qui ramène au menu principal.

## Informations renvoyées au joueur

- **Barre du haut :** les cinq caractéristiques en étoiles, les ressources financières, et les buffs et débuffs actifs (leur description s'affiche au survol).
- **Sur chaque carte :** le titre, l'horaire et la durée autorisés, le nombre de placements restants, et les effets chiffrés sur les caractéristiques. Une info-bulle (survol de la carte) explique en une phrase pourquoi cette action aide ou coûte.
- **Dans la grille :** les cours, les pauses et les cartes posées avec leurs effets.
- **Messages à l'écran :** carte refusée (hors de son horaire, pendant un cours, déjà posée ce jour-là, place gardée pour une carte obligatoire), carte retirée, sieste après une nuit blanche, cours manqués, loyer et fatigue de la semaine, oubli faute de révisions, passage en job obligatoire.
- **Bouton de semaine :** il indique s'il reste des cartes obligatoires à placer, la semaine à valider ou le passage des examens.
- **Création du personnage :** compteur de points restants, liste des effets actifs, notifications quand un buff ou un débuff apparaît ou disparaît.
- **Fin de partie :** le titre de la fin obtenue, un message, le score, les valeurs finales (santé mentale, intelligence, argent) et un bilan pédagogique qui explique ce que la partie montre selon le profil et les choix du joueur.

---

# Création de personnage

La scène [character_creation.tscn](character_creation/UI/character_creation.tscn) est ouverte par le bouton « Commencer » du menu principal. Dans Godot, lancer le projet avec **F5**, choisir un rôle, puis répartir les points à l’aide des curseurs. La confirmation enregistre le personnage dans `user://created_player.tres`, hors du dépôt. Ce fichier sert de modèle aux autres scènes.

## Choix du rôle et répartition des points

Les trois rôles disposent chacun de **5 points** et de **300 €** au départ. L’argent est affiché au-dessus des points et conserve sa valeur pendant la création.

| Rôle | Santé mentale | Intelligence | Endurance | Discipline | Motivation |
|---|---:|---:|---:|---:|---:|
| Étudiant natif | 8 | 5 | 5 | 5 | 5 |
| Étudiant étranger | 5 | 8 | 5 | 5 | 8 |
| Étudiant résident | 6 | 4 | 5 | 4 | 4 |

Chaque cran ajouté coûte un point. Redescendre le curseur restitue le point investi. Le repère indique la valeur de départ du rôle, qui sert de minimum. Le maximum est **10**. Changer de rôle avant la confirmation recommence la répartition avec les valeurs du nouveau rôle.

## Effets et notifications

[CharacterDraft](character_creation/Data/character_draft.gd) combine les effets initiaux du rôle et ceux débloqués par les caractéristiques, sans doublons. Les seuils s’appliquent aux valeurs affichées pendant la création.

| Caractéristique | Bonus | Malus |
|---|---|---|
| Discipline | À partir de 8 → `disciplined` | Jusqu’à 3 → `undisciplined` |
| Motivation | À partir de 8 → `motivated` | Jusqu’à 3 → `unmotivated` |
| Endurance | À partir de 8 → `resilient` | Jusqu’à 3 → `delicate` |
| Santé mentale | — | Jusqu’à 2 → `run-down` |

La liste des effets actifs est visible dès le choix du rôle. Ensuite, lorsqu’un effet apparaît ou disparaît, une notification s’affiche à droite du portrait centré. Gagner un bonus ou perdre un malus affiche un message vert. Perdre un bonus ou gagner un malus affiche un message rouge. Les couleurs viennent des variantes `NotificationGood` et `NotificationBad` du [thème commun](Design/themes/theme_commun.tres).

Chaque message remplace le précédent, clignote deux fois et relance le décompte. Le fondu commence 10 secondes après son apparition et dure une seconde.

## Configuration et sauvegarde

- [PlayerRole](character_creation/Data/player_role.gd) définit le nom, le portrait, les valeurs de départ, les effets initiaux et la liste de cartes du rôle (`cards`). Pour proposer un nouveau rôle, créer une ressource `PlayerRole`, puis l’ajouter au tableau **Roles** de la scène dans l’inspecteur.
- [StatRow](character_creation/UI/stat_row.gd) transmet les mouvements de son curseur au brouillon. Celui-ci vérifie le budget et les limites, puis avertit l’interface via le signal `changed`.
- À la confirmation, `CharacterDraft.finish()` verrouille la répartition et crée un [Player](character_creation/Data/player.gd) contenant le rôle, les cinq valeurs finales, l’argent et les identifiants des effets. La logique de jeu peut ensuite utiliser ces identifiants pour appliquer les effets.
- [L’interface](character_creation/UI/character_creation.gd) enregistre une copie dans `user://created_player.tres`, en remplaçant le modèle précédent. Après une sauvegarde réussie, elle émet `character_created` sans argument et ouvre l'emploi du temps (`InterfaceEDT.tscn`).

## Utiliser le personnage dans une autre scène

Ajouter ce script à un nœud de la scène de jeu. Le champ **Player File** de l’inspecteur permet de choisir le fichier généré. L’exemple le relit à l’ouverture de la scène pour récupérer la dernière création, même si ce chemin a déjà été chargé.

```gdscript
extends Node

@export_file("*.tres") var player_file: String = "user://created_player.tres"
var player: Player

func _ready() -> void:
	var template := ResourceLoader.load(player_file, "", ResourceLoader.CACHE_MODE_IGNORE) as Player
	if template == null:
		push_error("Impossible de charger le personnage : %s" % player_file)
		return
	player = template.copy()
```

Utiliser cette copie pour la partie et transmettre la même instance aux systèmes qui partagent la progression. Modifier son argent, ses caractéristiques ou ses listes d’effets préserve le modèle enregistré. `copy()` duplique aussi le rôle, mais les ressources externes référencées par celui-ci, comme le portrait ou une carte, peuvent rester partagées.

Le personnage n'est pas enregistré dans le dépôt : chaque création remplace le fichier précédent. 
