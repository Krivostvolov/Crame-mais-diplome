# Tests automatiques

`simu_jeu.gd` joue des parties complètes sur le vrai code du jeu (vraies scènes, vraies cartes, vraies règles, vrai écran de fin) et écrit un rapport. Les résultats sont décrits dans `TESTS.md`.

Depuis la racine du projet (Godot 4.7 installé, commande `godot` ou chemin complet) :

    cp tests/simu_jeu.gd _simu_tmp.gd
    godot --headless --path . -s res://_simu_tmp.gd -- 99
    rm -f _simu_tmp.gd _simu_tmp.gd.uid

Le nombre après `--` est le nombre de parties (99 = 3 parties par profil et par stratégie). Le rapport s'affiche dans le terminal et est enregistré dans `/tmp/simu_rapport.txt`. Le personnage enregistré du joueur est sauvegardé avant le test puis remis en place à la fin.

La partie « PROBLEMES TROUVES » du rapport doit afficher AUCUN.
