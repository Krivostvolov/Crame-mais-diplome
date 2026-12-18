#!/bin/bash
# Construit le paquet Debian du jeu à partir de l'export Linux de Godot.
# Usage : bash installer/build_deb.sh [dossier de l'export Linux] [dossier de sortie]
set -e
EXPORT_DIR="${1:-$HOME/exports/linux}"
SORTIE="${2:-$HOME/exports}"
RACINE="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="1.0"
NOM="crame-mais-diplome"
STAGING="$(mktemp -d)"
PKG="$STAGING/${NOM}_${VERSION}_amd64"

[ -f "$EXPORT_DIR/CrameMaisDiplome.x86_64" ] || { echo "Export Linux introuvable dans $EXPORT_DIR"; exit 1; }
[ -f "$EXPORT_DIR/CrameMaisDiplome.pck" ] || { echo "Fichier .pck introuvable dans $EXPORT_DIR"; exit 1; }
mkdir -p "$SORTIE"

install -d -m 755 "$PKG/DEBIAN" "$PKG/opt/$NOM" "$PKG/usr/bin" "$PKG/usr/share/applications" "$PKG/usr/share/pixmaps"
install -m 755 "$EXPORT_DIR/CrameMaisDiplome.x86_64" "$PKG/opt/$NOM/"
install -m 644 "$EXPORT_DIR/CrameMaisDiplome.pck" "$PKG/opt/$NOM/"
install -m 644 "$RACINE/LICENSE" "$RACINE/THIRD_PARTY_NOTICES.txt" "$PKG/opt/$NOM/"
install -m 644 "$RACINE/design/mini_logo.png" "$PKG/usr/share/pixmaps/$NOM.png"

cat > "$PKG/usr/bin/$NOM" <<'EOF'
#!/bin/sh
exec /opt/crame-mais-diplome/CrameMaisDiplome.x86_64 "$@"
EOF
chmod 755 "$PKG/usr/bin/$NOM"

cat > "$PKG/usr/share/applications/$NOM.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Cramé mais Diplômé
Comment=Jeu sérieux de gestion d'emploi du temps étudiant
Exec=/opt/crame-mais-diplome/CrameMaisDiplome.x86_64
Icon=crame-mais-diplome
Terminal=false
Categories=Game;Education;
EOF
chmod 644 "$PKG/usr/share/applications/$NOM.desktop"

TAILLE="$(du -sk "$PKG/opt" | cut -f1)"
cat > "$PKG/DEBIAN/control" <<EOF
Package: $NOM
Version: $VERSION
Section: games
Priority: optional
Architecture: amd64
Installed-Size: $TAILLE
Maintainer: Les 3 Mousquetaires <noreply@example.invalid>
Homepage: https://git.unistra.fr/les-3-trois-mousquetaires/pet26-t4-f
Description: Cramé mais Diplômé, jeu sérieux de gestion d'emploi du temps étudiant
 Jeu 2D réalisé avec Godot. Le joueur crée un étudiant (natif, étranger ou
 résident) puis organise cinq semaines de cours, de jobs et de loisirs avec
 des cartes d'actions, en protégeant sa santé mentale pour obtenir son diplôme.
EOF

dpkg-deb --build --root-owner-group "$PKG" "$SORTIE/${NOM}_${VERSION}_amd64.deb"
rm -rf "$STAGING"
echo "Paquet créé : $SORTIE/${NOM}_${VERSION}_amd64.deb"
