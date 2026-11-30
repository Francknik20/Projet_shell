#!/bin/sh
# Teste la commande inventaire sur un dossier temporaire connu.
DIR=$(cd "$(dirname "$0")" && pwd)

verifier() {
    if [ "$1" = "$2" ]; then
        echo "OK     : $2"
    else
        echo "ECHEC  : attendu '$1', obtenu '$2'" >&2
    fi
}

dossier_temp=$(mktemp -d) || exit 1
printf 'abcde' > "$dossier_temp/a.jpg"
printf 'abc'   > "$dossier_temp/b.PNG"
printf 'abcd'  > "$dossier_temp/c.pdf"
printf 'ab'    > "$dossier_temp/d.xyz"
printf 'c'     > "$dossier_temp/Makefile"

sortie=$(sh "$DIR/../bin/rangetout.sh" inventaire "$dossier_temp")

verifier "Images : 2 fichier(s) 8 o"      "$(echo "$sortie" | grep '^Images')"
verifier "Documents : 1 fichier(s) 4 o"   "$(echo "$sortie" | grep '^Documents')"
verifier "Archives : 0 fichier(s) 0 o"    "$(echo "$sortie" | grep '^Archives')"
verifier "Autres : 2 fichier(s) 3 o"      "$(echo "$sortie" | grep '^Autres')"
verifier "Total : 5 fichier(s), 15 o"     "$(echo "$sortie" | grep '^Total')"
verifier "Les 3 plus gros : a.jpg (5 o), c.pdf (4 o), b.PNG (3 o)" \
         "$(echo "$sortie" | grep '^Les 3')"
verifier "Fichiers de plus de 30 jours : 0" "$(echo "$sortie" | grep '^Fichiers')"

sh "$DIR/../bin/rangetout.sh" inventaire "$dossier_temp/absent" 2>/dev/null
verifier "2" "$?"
sh "$DIR/../bin/rangetout.sh" inventaire 2>/dev/null
verifier "1" "$?"

if [ -n "$dossier_temp" ] && [ -d "$dossier_temp" ]; then
    rm -rf "$dossier_temp"
fi