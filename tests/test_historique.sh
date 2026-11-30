#!/bin/sh
# Teste la commande historique avec un journal temporaire.
DIR=$(cd "$(dirname "$0")" && pwd)
RANGETOUT="$DIR/../bin/rangetout.sh"

verifier() {
    if [ "$1" = "$2" ]; then
        echo "OK     : $2"
    else
        echo "ECHEC  : attendu '$1', obtenu '$2'" >&2
    fi
}

dossier_temp=$(mktemp -d) || exit 1
RANGETOUT_JOURNAL="$dossier_temp/test.log"
export RANGETOUT_JOURNAL

# Journal absent
verifier "Aucun historique : le journal est vide ou n'existe pas encore." \
         "$(sh "$RANGETOUT" historique)"

cat > "$RANGETOUT_JOURNAL" <<EOF
20261009-101532|MOVE|/home/toto/Tel/photo.jpg|/home/toto/Tel/Images/photo.jpg
20261009-101532|MOVE|/home/toto/Tel/cours.pdf|/home/toto/Tel/Documents/cours.pdf
20261011-180200|MOVE|/home/toto/Bureau/rapport.docx|/home/toto/Bureau/Documents/rapport.docx
EOF

sortie=$(sh "$RANGETOUT" historique)
verifier "3" "$(echo "$sortie" | wc -l | tr -d ' ')"
verifier "09/10/2026 à 10h15 Déplacé photo.jpg -> Images/ [/home/toto/Tel]" \
         "$(echo "$sortie" | head -n 1)"

sortie=$(sh "$RANGETOUT" historique /home/toto/Bureau)
verifier "Historique de /home/toto/Bureau" "$(echo "$sortie" | head -n 1)"
verifier "11/10/2026 à 18h02 Déplacé rapport.docx -> Documents/" \
         "$(echo "$sortie" | tail -n 1)"

verifier "Aucune action enregistrée pour ce dossier." \
         "$(sh "$RANGETOUT" historique /autre | tail -n 1)"

sh "$RANGETOUT" historique a b 2>/dev/null
verifier "1" "$?"

if [ -n "$dossier_temp" ] && [ -d "$dossier_temp" ]; then
    rm -rf "$dossier_temp"
fi