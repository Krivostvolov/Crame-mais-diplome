#!/bin/bash
# Reconstruit tous les livrables à partir de la branche en cours :
# exports Linux et Windows, archives zip, paquet .deb, empreintes.
# Usage : GODOT=/chemin/vers/godot bash installer/build_all.sh
set -e
RACINE="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${OUT:-$HOME/exports}"
GODOT="${GODOT:-$(command -v godot || command -v godot4 || true)}"
[ -x "$GODOT" ] || { echo "Godot introuvable : lancer avec GODOT=/chemin/vers/godot bash installer/build_all.sh"; exit 1; }
cd "$RACINE"
COMMIT="$(git rev-parse --short HEAD) sur $(git branch --show-current)"
echo "Construction à partir du commit $COMMIT"
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
    echo "ATTENTION : des modifications non commitées seront incluses dans l'export."
fi
rm -rf "$OUT/linux" "$OUT/windows"
mkdir -p "$OUT/linux" "$OUT/windows"
"$GODOT" --headless --path "$RACINE" --export-release "Linux" "$OUT/linux/CrameMaisDiplome.x86_64"
"$GODOT" --headless --path "$RACINE" --export-release "Windows Desktop" "$OUT/windows/CrameMaisDiplome.exe"
for d in linux windows; do
    printf 'Jeu construit à partir du commit %s le %s\n' "$COMMIT" "$(date '+%d/%m/%Y à %H:%M')" > "$OUT/$d/VERSION.txt"
    cp LICENSE THIRD_PARTY_NOTICES.txt "$OUT/$d/"
    rm -f "$OUT/CrameMaisDiplome-$d.zip"
    (cd "$OUT" && python3 -c "import shutil; shutil.make_archive('CrameMaisDiplome-$d', 'zip', '$d')")
done
bash "$RACINE/installer/build_deb.sh" "$OUT/linux" "$OUT"
echo ""
echo "=== livrables ==="
ls -l "$OUT"/*.zip "$OUT"/*.deb
echo ""
echo "=== empreintes SHA-256 ==="
(cd "$OUT" && sha256sum *.zip *.deb)
