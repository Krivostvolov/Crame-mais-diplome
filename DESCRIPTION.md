# Cramé mais Diplômé : description du jeu

Cramé mais Diplômé est un jeu sérieux 2D, en français, qui se joue seul sur cinq semaines de vie étudiante. Cette page décrit les objectifs pédagogiques, le type de jeu, les actions du joueur et les informations que le jeu lui renvoie. La partie sur la création du personnage se trouve plus bas.

## Objectifs pédagogiques

Parmi les objectifs du cahier des charges, nous en avons retenu quatre :

1. **Sensibiliser à la santé mentale et au bien-être des étudiants.** La santé mentale est une jauge que le joueur doit protéger : elle baisse avec le travail, les démarches, la fatigue et le manque d'argent, et la partie s'arrête si elle tombe à zéro.
2. **Faire découvrir les difficultés liées à la mobilité et à la migration étudiante.** Le profil d'étudiant étranger commence avec d'autres valeurs et doit faire une démarche obligatoire à la préfecture chaque semaine à partir de la semaine 2, qui coûte beaucoup de santé mentale (-4) et prend la place des cours.
3. **Montrer l'effet de la précarité financière.** Un loyer de 60 € et des courses à 30 € pèsent chaque semaine sur un budget de départ de 300 €. Quand l'argent tombe à zéro, un job et la rédaction d'un CV deviennent obligatoires, et les repas à la maison et les sorties sont bloqués.
4. **Faire comprendre qu'il faut arbitrer entre réussite scolaire et bien-être.** Chaque carte a un gain et un coût : réviser fait progresser l'intelligence mais fatigue, le ménage et les sorties soulagent le moral mais coûtent de l'endurance, de la motivation ou de l'argent, une nuit blanche rapporte beaucoup d'intelligence mais fait sécher les cours du lendemain matin.

## Description du jeu

**Genre :** jeu sérieux de gestion d'emploi du temps par cartes, au tour par tour (un tour = une semaine), dans un décor de vie étudiante.

**Déroulement :** menu principal, création du personnage, puis cinq semaines à organiser. Chaque semaine, le joueur place des cartes d'actions dans une grille de 5 jours (du lundi au vendredi) découpée en créneaux de 30 minutes, de 8h à 21h, autour des cours déjà inscrits (en général de 8h30 à 12h30 et de 14h à 18h, avec une pause à midi ; les cours changent d'une semaine à l'autre). Quand tout est placé, il valide la semaine. À la fin de la cinquième semaine, il passe les examens et la partie se termine.

**Personnage :** trois profils (étudiant natif, étranger ou résident) avec cinq caractéristiques sur 10 (santé mentale, intelligence, endurance, discipline, motivation) et de l'argent. Certaines valeurs débloquent des bonus (buffs) ou des malus (débuffs) : une forte discipline réduit les pertes de santé mentale des cartes, une forte motivation augmente les gains d'intelligence, et leurs contraires font l'inverse. La liste complète des effets est dans la partie « Création de personnage ». En partie, les effets sont recalculés au début de chaque semaine.

**Cartes :** réviser, faire du sport, sortir entre amis, repas maison, faire le ménage, pause café, écouter de la musique, fumer, job, nuit blanche, rédiger un CV, et des cartes obligatoires : faire les courses (chaque semaine), s'inscrire et chercher un logement (semaine 1), aller à la préfecture (étudiants étrangers, chaque semaine à partir de la semaine 2), aider ses parents (étudiants résidents, chaque semaine à partir de la semaine 2). Les étudiants natifs ont en plus la carte « Appeler parents » (à partir de la semaine 3), qui rapporte de l'argent. Fumer devient obligatoire chaque semaine dès qu'on l'a posé une fois (dépendance). Chaque carte a des horaires autorisés, une durée, un nombre de placements par semaine et des effets sur les caractéristiques. Après une nuit blanche (ou un job), une sieste automatique remplace les cours du lendemain matin.

**Règles de la grille :**
- Une carte se pose en cliquant sur son créneau de départ, dans la plage horaire indiquée sur la carte. Elle peut recouvrir une pause ou un cours, mais pas une autre carte.
- Un cours recouvert est un cours manqué : chaque cours manqué dans la semaine coûte 1 point d'intelligence. Retirer la carte rend le cours et l'intelligence. De plus, chaque semaine où au moins un cours est manqué, la discipline baisse de 1.
- Une même carte ne se pose qu'une fois par jour, dans la limite de son nombre de placements par semaine. On ne peut pas poser plus de 6 cartes par semaine (la sieste automatique n'est pas comptée). Les cartes obligatoires encore à placer gardent leur place : les autres cartes ne peuvent pas prendre les 6 places. Les caractéristiques sont recalculées à chaque pose ou retrait de carte, à partir de celles du début de semaine : retirer toutes les cartes les remet exactement comme au début de la semaine, et elles restent entre 0 et 10.
- Le jeu refuse une pose qui empêcherait de placer une carte obligatoire encore en attente.
- Plafond à 10 : une carte facultative est refusée si elle ferait dépasser 10 à une caractéristique (message du type « Trop d'endurance pour « Pause café » »). Les cartes obligatoires ne sont jamais refusées pour cette raison.
- Une nuit blanche (ou un job) est impossible le vendredi : la sieste du lendemain n'entrerait pas dans la semaine. Le lendemain, la sieste remplace les cours du matin, et seulement le premier cours pour une personne endurante. La sieste ne se retire pas seule : elle part avec la carte qui l'a déclenchée.

**Règles de la semaine :**
- Les cartes obligatoires (courses, inscription, logement, préfecture pour les étudiants étrangers, aide aux parents pour les étudiants résidents, fumer une fois la dépendance installée, et job et CV quand l'argent est à zéro) doivent être placées avant de valider la semaine.
- À la validation, moins de 2 révisions dans la semaine (1 seule pour une personne « vive d'esprit ») font oublier une partie du cours : -1 intelligence. Cette règle s'applique aussi avant les examens.
- Ensuite, le loyer de 60 € est prélevé et la fatigue coûte 1 point de santé mentale. Une personne épuisée (santé mentale à 2 ou moins) perd en plus 1 point sur toutes ses caractéristiques.
- Si l'argent tombe à zéro (ou moins), le job et le CV deviennent obligatoires, les repas et les sorties sont bloqués, et la santé mentale baisse de 2. Quand l'argent revient au-dessus de zéro, le job n'est plus obligatoire et la santé mentale remonte de 2.
- La partie s'arrête si la santé mentale ou l'intelligence est à zéro à la validation. Pour être diplômé, il faut finir avec au moins 6 en intelligence ; avec au moins 6 en santé mentale, la fin est « sereine ».

**Valeurs des cartes** (valeurs écrites sur les cartes ; les buffs, les débuffs et l'épuisement les modifient) :

| Carte | Durée | Par semaine | Effets |
|---|---:|---:|---|
| Réviser | 3 h | 5 | santé mentale -2, intelligence +2, endurance -1, discipline +2 |
| Séance de sport | 1 h | 2 | santé mentale +2, endurance +1, motivation +1 |
| Sortir entre amis | 3 h | 2 | santé mentale +2, discipline -2, motivation +2, argent -20 € |
| Repas maison (18h-20h) | 1 h | 5 | santé mentale +1, motivation +1, argent -10 € |
| Faire le ménage | 2 h | 1 | santé mentale +2, endurance -2, motivation -2 |
| Pause café (12h30-14h) | 1 h | 5 | endurance +2 |
| Écouter de la musique (dès 18h) | 1 h 30 | 2 | santé mentale +1, motivation +1 |
| Fumer | 1 h | 1 | santé mentale +1, endurance -1, argent -10 € (une fois posée, elle devient obligatoire chaque semaine : dépendance) |
| Job étudiant (dès 17h) | 4 h | 2 | santé mentale -2, motivation -2, argent +40 € (puis sieste le lendemain) |
| Nuit blanche (dès 20h) | 1 h | 1 | intelligence +4 (puis sieste le lendemain) |
| Sieste (automatique) | 4 h 30 |  | santé mentale -4, discipline -2 |
| Rédiger un CV | 2 h | 1 | discipline +2, motivation -1 |
| Faire les courses (obligatoire) | 2 h | 1 | santé mentale +2, motivation -2, argent -30 € |
| Inscription (obligatoire, semaine 1) | 1 h | 1 | santé mentale -2, endurance -2 |
| Chercher un logement (obligatoire, semaine 1, dès 14h) | 2 h | 1 | santé mentale -2 |
| Aller à la préfecture (obligatoire, étudiant étranger, dès la semaine 2, avant 12h30) | 4 h 30 | 1 | santé mentale -4 |
| Aider tes parents (obligatoire, étudiant résident, dès la semaine 2, dès 18h) | 2 h | 1 | santé mentale -2 |
| Appeler parents (étudiant natif, dès la semaine 3, dès 18h) | 1 h | 1 | santé mentale -1, argent +50 € |

**Fins :** abandon (santé mentale à zéro), abandon volontaire (bouton « Abandonner »), échec académique (intelligence inférieure à 6), diplômé épuisé (santé mentale inférieure à 6), diplômé serein. Le score vaut 100 points par point de santé mentale et d'intelligence, 10 points par point d'endurance, de discipline et de motivation, et 1 point par tranche de 10 € restants (le score est nul en cas d'abandon volontaire).

## Actions du joueur

- **Créer son personnage :** choisir un profil, répartir les points sur les caractéristiques, puis confirmer.
- **Placer une carte :** cliquer sur une carte du panneau, puis sur le créneau de départ dans la grille (l'aperçu est vert si la carte peut être posée, rouge sinon). Clic droit ou Échap pour annuler.
- **Retirer une carte :** cliquer sur une carte posée dans la grille. Ses effets sont annulés et elle redevient disponible. La sieste est automatique : elle part avec la nuit blanche ou le job qui l'a déclenchée.
- **Valider la semaine :** cliquer sur le bouton de validation, possible quand les cartes obligatoires sont placées. À la dernière semaine, le bouton devient « Passer les examens ».
- **Abandonner :** bouton « Abandonner la partie » sous le bouton de semaine. Après confirmation, la partie s'arrête et l'écran de fin affiche « Abandon volontaire » avec un bilan pédagogique.
- **Lire les effets actifs :** survoler la zone des buffs et débuffs de la barre du haut.
- **Régler le son :** musique et effets sonores depuis les paramètres du menu principal.
- **Plein écran :** touche F11 pendant la partie (Échap pour en sortir).
- **Rejouer :** bouton de l'écran de fin, qui ramène au menu principal.

## Informations renvoyées au joueur

- **Barre du haut :** les cinq caractéristiques sous forme de cases (10 au maximum), les ressources financières, et les buffs et débuffs actifs (leur description s'affiche au survol).
- **Sur chaque carte :** le titre, l'horaire et la durée autorisés, le nombre de placements restants, et les effets chiffrés sur les caractéristiques. Une info-bulle (survol de la carte) explique en une phrase pourquoi cette action aide ou coûte.
- **Dans la grille :** les cours, les pauses et les cartes posées avec leurs effets.
- **Messages à l'écran :** carte refusée (hors de son horaire, déjà posée ce jour-là, place gardée pour une carte obligatoire, 6 cartes déjà posées), carte retirée, sieste après une nuit blanche, cours manqués, loyer et fatigue de la semaine, oubli faute de révisions, passage en job obligatoire.
- **Bouton de semaine :** il indique s'il reste des cartes obligatoires à placer, la semaine à valider ou le passage des examens.
- **Création du personnage :** compteur de points restants, liste des effets actifs, notifications quand un buff ou un débuff apparaît ou disparaît.
- **Fin de partie :** le titre de la fin obtenue, un message, le score, les valeurs finales (santé mentale, intelligence, argent) et un bilan pédagogique qui explique ce que la partie montre selon le profil et les choix du joueur.

---

# Création de personnage

La scène [character_creation.tscn](character_creation/ui/character_creation.tscn) est ouverte par le bouton « Commencer » du menu principal. Dans Godot, lancer le projet avec **F5**, choisir un rôle, puis répartir les points à l’aide des curseurs. La confirmation enregistre le personnage dans `user://created_player.tres`, hors du dépôt. Ce fichier sert de modèle aux autres scènes.

## Choix du rôle et répartition des points

Les trois rôles disposent chacun de **5 points** et de **300 €** au départ. L’argent est affiché au-dessus des points et conserve sa valeur pendant la création.

| Rôle | Santé mentale | Intelligence | Endurance | Discipline | Motivation |
|---|---:|---:|---:|---:|---:|
| Étudiant natif | 8 | 5 | 5 | 5 | 5 |
| Étudiant étranger | 5 | 8 | 5 | 5 | 8 |
| Étudiant résident | 6 | 4 | 5 | 4 | 4 |

Chaque cran ajouté coûte un point. Redescendre le curseur restitue le point investi. Le repère indique la valeur de départ du rôle, qui sert de minimum. Le maximum est **10**. Changer de rôle avant la confirmation recommence la répartition avec les valeurs du nouveau rôle.

## Effets et notifications

[CharacterDraft](character_creation/data/character_draft.gd) combine les effets initiaux du rôle et ceux débloqués par les caractéristiques, sans doublons. Les seuils s’appliquent aux valeurs affichées pendant la création.

| Caractéristique | Bonus | Malus |
|---|---|---|
| Discipline | À partir de 8 → `disciplined` | Jusqu’à 3 → `undisciplined` |
| Motivation | À partir de 8 → `motivated` | Jusqu’à 3 → `unmotivated` |
| Endurance | À partir de 8 → `resilient` | Jusqu’à 3 → `delicate` |
| Santé mentale | — | Jusqu’à 2 → `run-down` |
| Intelligence | À partir de 8 → `quick-witted` | — |

Effet de chaque buff et débuff en partie :

| Effet | Nom affiché | Effet en jeu |
|---|---|---|
| `disciplined` | Discipliné | Les pertes de santé mentale des cartes sont réduites. |
| `undisciplined` | Indiscipliné | Les pertes de santé mentale des cartes sont augmentées. |
| `motivated` | Motivé | Les gains d'intelligence des cartes sont augmentés. |
| `unmotivated` | Démotivé | Les gains d'intelligence des cartes sont réduits. |
| `resilient` | Endurant | Après une nuit blanche, seul le premier cours du lendemain est séché. |
| `delicate` | Fragile | Aucune atténuation après une nuit blanche : tous les cours du lendemain matin sont séchés. |
| `run-down` | Épuisé | Chaque semaine, les cinq caractéristiques baissent de 1, et chaque carte posée coûte 1 point de plus sur les caractéristiques qu'elle modifie. |
| `quick-witted` | Vif d'esprit | Une seule séance de révision par semaine suffit (au lieu de deux). |

La liste des effets actifs est visible dès le choix du rôle. Ensuite, lorsqu’un effet apparaît ou disparaît, une notification s’affiche à droite du portrait centré. Gagner un bonus ou perdre un malus affiche un message vert. Perdre un bonus ou gagner un malus affiche un message rouge. Les couleurs viennent des variantes `NotificationGood` et `NotificationBad` du [thème commun](design/themes/theme_commun.tres).

Chaque message remplace le précédent, clignote deux fois et relance le décompte. Le fondu commence 6 secondes après son apparition et dure une seconde.

## Configuration et sauvegarde

- [PlayerRole](character_creation/data/player_role.gd) définit le nom, le portrait, les valeurs de départ, et les effets initiaux. Pour proposer un nouveau rôle, créer une ressource `PlayerRole`, puis l’ajouter au tableau **Roles** de la scène dans l’inspecteur. Une carte réservée à un rôle indique son identifiant dans son champ `profile` (le champ `cards` du rôle n’est pas utilisé par le jeu).
- [StatRow](character_creation/ui/stat_row.gd) transmet les mouvements de son curseur au brouillon. Celui-ci vérifie le budget et les limites, puis avertit l’interface via le signal `changed`.
- À la confirmation, `CharacterDraft.finish()` verrouille la répartition et crée un [Player](character_creation/data/player.gd) contenant le rôle, les cinq valeurs finales, l’argent et les identifiants des effets. La logique de jeu peut ensuite utiliser ces identifiants pour appliquer les effets.
- [L’interface](character_creation/ui/character_creation.gd) enregistre une copie dans `user://created_player.tres`, en remplaçant le modèle précédent. Après une sauvegarde réussie, elle émet `character_created` sans argument et ouvre l'emploi du temps (`interface_edt.tscn`).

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
