# Installation et utilisation de Cramé mais Diplômé

## Configuration requise

- Windows 10 ou 11 (64 bits), Linux 64 bits (x86_64), ou macOS.
- Une carte graphique compatible OpenGL 3.3 (le jeu utilise le rendu « Compatibility » de Godot).
- Environ 150 Mo d'espace disque et un écran d'au moins 1280 x 720.
- Aucune connexion Internet : le jeu fonctionne hors ligne.

## Où télécharger le jeu

Les fichiers à télécharger et leurs liens se trouvent dans le `README.md`, section « Téléchargement ».

## Installation sous Windows

### Avec l'installateur (si le fichier est fourni)

L'installateur `CrameMaisDiplome-Setup.exe` se fabrique sous Windows avec Inno Setup (voir `installer/README.md`). S'il n'est pas fourni, utiliser la version sans installateur ci-dessous.

1. Télécharger `CrameMaisDiplome-Setup.exe`.
2. Double-cliquer dessus et suivre les étapes (choix du dossier, raccourci sur le Bureau).
3. Lancer le jeu depuis le menu Démarrer ou depuis le raccourci.

### Sans installateur

1. Télécharger `CrameMaisDiplome-windows.zip` et le décompresser dans un dossier.
2. Double-cliquer sur `CrameMaisDiplome.exe`. Le fichier `CrameMaisDiplome.pck` doit rester à côté de l'exécutable.

Windows peut afficher « Windows a protégé votre ordinateur », car le jeu n'est pas signé. Cliquer sur « Informations complémentaires », puis sur « Exécuter quand même ».

## Installation sous Linux

### Avec le paquet .deb (Debian, Ubuntu et dérivés)

1. Télécharger `crame-mais-diplome_1.0_amd64.deb`.
2. Installer le paquet : `sudo apt install ./crame-mais-diplome_1.0_amd64.deb`
3. Lancer « Cramé mais Diplômé » depuis le menu des applications, ou taper `crame-mais-diplome` dans un terminal.

### Sans installation (archive)

1. Télécharger `CrameMaisDiplome-linux.zip`.
2. Dans un terminal, depuis le dossier du téléchargement : `python3 -m zipfile -e CrameMaisDiplome-linux.zip crame` (ou `unzip` si disponible), puis `cd crame`.
3. Taper `chmod +x CrameMaisDiplome.x86_64`, puis `./CrameMaisDiplome.x86_64`. Le fichier `CrameMaisDiplome.pck` doit rester à côté.

## Installation sous macOS

1. Télécharger `crame_mais_diplome.dmg` (lien dans le `README.md`).
2. Double-cliquer sur le fichier, puis lancer « Cramé mais Diplômé ».
3. Le jeu n'est pas signé : si le Mac refuse de l'ouvrir, faire un clic droit sur le jeu, puis « Ouvrir », puis « Ouvrir » à nouveau.

## Lancer le jeu depuis les sources (toutes plateformes, dont macOS)

1. Installer Godot 4.7 : https://godotengine.org
2. Récupérer le dépôt : `git clone https://git.unistra.fr/les-3-trois-mousquetaires/pet26-t4-f.git`
3. Ouvrir le fichier `project.godot` avec Godot, puis appuyer sur F5.

## Utilisation

Les règles du jeu sont dans le `README.md`, section « Comment jouer », et en détail dans `DESCRIPTION.md`. Tout se joue à la souris ; la touche F11 active le plein écran pendant la partie.

## Sauvegarde du personnage

Le personnage créé est enregistré automatiquement, hors du dossier du jeu, et remplacé à chaque nouvelle création :

- Windows : `%APPDATA%\Godot\app_userdata\Cramé mais Diplômé\`
- Linux : `~/.local/share/godot/app_userdata/Cramé mais Diplômé/`

## Désinstallation

- Windows : Paramètres, Applications, puis « Crame mais Diplome », Désinstaller (installateur) ; sinon supprimer le dossier décompressé.
- Linux : `sudo apt remove crame-mais-diplome` (paquet .deb) ; sinon supprimer le dossier décompressé.
- Facultatif : supprimer le dossier de sauvegarde indiqué ci-dessus.

## Problèmes courants

- **Écran noir ou jeu qui ne s'ouvre pas :** mettre à jour les pilotes graphiques (le jeu exige OpenGL 3.3).
- **« Permission denied » sous Linux :** taper `chmod +x CrameMaisDiplome.x86_64`.
- **Pas de son :** vérifier le volume du système, puis les réglages de musique et d'effets sonores dans « Paramètres » du menu principal.
- **Message d'erreur au lancement :** vérifier que le fichier `.pck` est dans le même dossier que l'exécutable.
