# Suivi des tests

Objectif : au moins 30 parties complètes (10 par membre), tous profils confondus, jouées sur la version finale du jeu.

## Protocole

- Lancer le jeu depuis le menu principal, créer un personnage, puis jouer les 5 semaines jusqu'à l'écran de fin (ou jusqu'à l'abandon).
- Varier les profils (natif, étranger, résident) et les stratégies (équilibrée, tout réviser, sport et révisions en boucle, nuits blanches, jobs, ne rien faire...).
- Noter chaque partie dans le tableau, et tout bug rencontré avec la façon de le reproduire.

## Comportements attendus

| Stratégie | Résultat attendu |
| --- | --- |
| Ne rien faire | échec académique ou abandon |
| Sport et révisions en boucle | épuisement ou abandon avant la fin |
| Tout réviser, sans repos | abandon |
| Fête et sorties uniquement | échec académique |
| Jeu varié (repos, repas, job quand l'argent baisse, au moins 2 révisions par semaine) | diplôme |

## Tests automatiques

Un simulateur (`tests/simu_jeu.gd`) joue des parties complètes sur le vrai code du jeu : vraies scènes, vraies cartes, vraies règles et vrai écran de fin, pour les trois profils et plusieurs stratégies (au hasard, équilibrée, tout réviser, sport et révisions, ne rien faire, fête, nuits blanches, job). Il vérifie en particulier :

- la création du personnage et sa sauvegarde ;
- qu'une carte obligatoire peut toujours être posée (aucun blocage) ;
- que les caractéristiques restent entre 0 et 10 ;
- que retirer des cartes, dans n'importe quel ordre, remet exactement les valeurs d'avant ;
- qu'un clic refusé ne modifie rien ;
- les compteurs de cartes, les chevauchements, le loyer, le passage des semaines ;
- la fin de partie obtenue, le score et les textes de l'écran de fin.

Mode d'emploi : `tests/LISEZMOI.md`. Ces parties s'ajoutent aux parties jouées à la main ci-dessous, elles ne les remplacent pas.

## Parties jouées

| N° | Testeur | Profil | Stratégie | Fin obtenue | Score | Bugs ou remarques |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | | | | | | |
| 2 | | | | | | |
| 3 | | | | | | |
| 4 | | | | | | |
| 5 | | | | | | |
| 6 | | | | | | |
| 7 | | | | | | |
| 8 | | | | | | |
| 9 | | | | | | |
| 10 | | | | | | |
| 11 | | | | | | |
| 12 | | | | | | |
| 13 | | | | | | |
| 14 | | | | | | |
| 15 | | | | | | |
| 16 | | | | | | |
| 17 | | | | | | |
| 18 | | | | | | |
| 19 | | | | | | |
| 20 | | | | | | |
| 21 | | | | | | |
| 22 | | | | | | |
| 23 | | | | | | |
| 24 | | | | | | |
| 25 | | | | | | |
| 26 | | | | | | |
| 27 | | | | | | |
| 28 | | | | | | |
| 29 | | | | | | |
| 30 | | | | | | |

## Bilan des tests

À remplir à la fin : nombre de parties jouées, fins obtenues par profil, bugs trouvés et corrigés.
