# Cramé mais Diplômé : description du jeu

Cramé mais Diplômé est un jeu sérieux 2D, en français, qui se joue seul sur cinq semaines de vie étudiante. Cette page décrit les objectifs pédagogiques, le type de jeu, les actions du joueur et les informations que le jeu lui renvoie. La partie sur la création du personnage se trouve plus bas.

## Objectifs pédagogiques

Parmi les objectifs du cahier des charges, nous en avons retenu quatre :

1. **Sensibiliser à la santé mentale et au bien-être des étudiants.** La santé mentale est une jauge que le joueur doit protéger : elle baisse avec le travail, les démarches, la fatigue et le manque d'argent, et la partie s'arrête si elle tombe à zéro.
2. **Faire découvrir les difficultés liées à la mobilité et à la migration étudiante.** Le profil d'étudiant étranger commence avec d'autres valeurs et doit faire une démarche obligatoire à la préfecture chaque semaine à partir de la semaine 2.
3. **Montrer l'effet de la précarité financière.** Un loyer est prélevé chaque semaine. Quand l'argent tombe à zéro, un job devient obligatoire et les repas à la maison et les sorties sont bloqués.
4. **Faire comprendre qu'il faut arbitrer entre réussite scolaire et bien-être.** Chaque carte a un gain et un coût : réviser fait progresser l'intelligence mais fatigue, le ménage et les sorties soulagent le moral mais coûtent de l'intelligence, une nuit blanche rapporte beaucoup mais fait sécher les cours du lendemain.

## Description du jeu

**Genre :** jeu sérieux de gestion d'emploi du temps par cartes, au tour par tour (un tour = une semaine), dans un décor de vie étudiante.

**Déroulement :** menu principal, création du personnage, puis cinq semaines à organiser. Chaque semaine, le joueur place des cartes d'actions dans une grille de 7 jours découpée en créneaux de 30 minutes, de 8h à 23h, autour des cours déjà inscrits. Quand tout est placé, il valide la semaine. À la fin de la cinquième semaine, il passe les examens et la partie se termine.

**Personnage :** trois profils (étudiant natif, étranger ou résident) avec cinq caractéristiques (santé mentale, intelligence, endurance, discipline, motivation) et de l'argent. Certaines valeurs débloquent des bonus ou des malus : par exemple, une forte discipline réduit les pertes de santé mentale.

**Cartes :** réviser, faire du sport, sortir entre amis, repas maison, faire le ménage, job étudiant, job en restauration, nuit blanche, et des cartes obligatoires (inscription, chercher un logement, aller à la préfecture pour les étudiants étrangers). Chaque carte a des jours et des horaires autorisés, une durée, un nombre de placements par semaine et des effets sur les caractéristiques. Après une nuit blanche, une sieste remplace les cours du lendemain matin.

**Fins :** abandon (santé mentale à zéro), échec académique, diplômé épuisé, diplômé serein. Un score permet de comparer les parties.

## Actions du joueur

- **Créer son personnage :** choisir un profil, répartir les points sur les caractéristiques, puis confirmer.
- **Placer une carte :** cliquer sur « Placer » sous une carte. Elle est posée au premier créneau libre autorisé du jour affiché.
- **Retirer une carte :** cliquer sur une carte posée dans la grille. Ses effets sont annulés et elle redevient disponible (sauf la sieste, qui est automatique).
- **Changer de jour :** utiliser les flèches ‹ et › sous la grille.
- **Valider la semaine :** cliquer sur le bouton de validation, possible quand les cartes obligatoires sont placées. À la dernière semaine, le bouton devient « Passer les examens ».
- **Lire les effets actifs :** survoler la zone des buffs et débuffs de la barre du haut.
- **Régler le son :** musique et effets sonores depuis les paramètres du menu principal.
- **Plein écran :** touche F11 pendant la partie.
- **Rejouer :** bouton de l'écran de fin, qui ramène au menu principal.

## Informations renvoyées au joueur

- **Barre du haut :** les cinq caractéristiques en étoiles, les ressources financières, et les buffs et débuffs actifs (leur description s'affiche au survol).
- **Sur chaque carte :** le titre, les jours, les horaires et la durée autorisés, le nombre de placements restants, et les effets chiffrés sur les caractéristiques. Une info-bulle (survol de la carte) explique en une phrase pourquoi cette action aide ou coûte.
- **Dans la grille :** les cours, les pauses et les cartes posées avec leurs effets.
- **Messages à l'écran :** carte refusée (mauvais jour ou horaire, plus de place, place gardée pour une carte obligatoire), carte retirée, sieste après une nuit blanche, loyer payé, passage en job obligatoire.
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
