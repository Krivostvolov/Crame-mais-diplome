# Fabriquer les installateurs

## Paquet Linux (.deb)

Prérequis : l'export Linux de Godot (Projet, Exporter, Linux) dans `~/exports/linux`, et l'outil `dpkg-deb`.

Le paquet est créé dans `~/exports/`. Pour choisir d'autres dossiers : `bash installer/build_deb.sh <dossier de l'export Linux> <dossier de sortie>`.

## Installateur Windows (Setup.exe)

Prérequis, sur un PC Windows : Inno Setup 6.3 ou plus récent (https://jrsoftware.org/isinfo.php).

1. Exporter le jeu pour Windows depuis Godot, puis copier `CrameMaisDiplome.exe` et `CrameMaisDiplome.pck` dans `installer/build/`.
2. Ouvrir `installer/CrameMaisDiplome.iss` avec Inno Setup, puis menu Build, Compile.
3. L'installateur `CrameMaisDiplome-Setup.exe` est créé dans `installer/sortie/`.
