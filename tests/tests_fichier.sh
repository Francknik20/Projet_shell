#!/bin/sh
# Teste lib/fichiers.sh. Utilisable depuis n'importe quel dossier.
DIR=$(cd "$(dirname "$0")" && pwd)
. "$DIR/../lib/fichiers.sh"

verifier() {
    # $1 = valeur attendue, $2 = valeur obtenue
    if [ "$1" = "$2" ]; then
        echo "OK     : $2"
    else
        echo "ECHEC  : attendu '$1', obtenu '$2'" >&2
    fi
}

dossier_temp=$(mktemp -d) || exit 1

verifier "jpg" "$(extension_de photo.jpg)"
verifier "JPG" "$(extension_de photo.JPG)"
verifier "gz"  "$(extension_de archive.tar.gz)"
verifier ""    "$(extension_de Makefile)"
verifier ""    "$(extension_de .bashrc)"
verifier ""    "$(extension_de fichier.)"

printf 'abcde' > "$dossier_temp/cinq.txt"
verifier "5" "$(taille_octets "$dossier_temp/cinq.txt")"

verifier "a.txt" "$(nom_sans_collision "$dossier_temp" a.txt)"
touch "$dossier_temp/a.txt"
verifier "a-1.txt" "$(nom_sans_collision "$dossier_temp" a.txt)"
touch "$dossier_temp/a-1.txt"
verifier "a-2.txt" "$(nom_sans_collision "$dossier_temp" a.txt)"

touch "$dossier_temp/Makefile"
verifier "Makefile-1" "$(nom_sans_collision "$dossier_temp" Makefile)"

if [ -n "$dossier_temp" ] && [ -d "$dossier_temp" ]; then
    rm -rf "$dossier_temp"
fi