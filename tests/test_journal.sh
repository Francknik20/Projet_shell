#!/bin/sh
# Teste lib/journal.sh. Utilisable depuis n'importe quel dossier.
DIR=$(cd "$(dirname "$0")" && pwd)
. "$DIR/../lib/journal.sh"

verifier() {
    if [ "$1" = "$2" ]; then
        echo "OK     : $2"
    else
        echo "ECHEC  : attendu '$1', obtenu '$2'" >&2
    fi
}

dossier_temp=$(mktemp -d) || exit 1
JOURNAL_FICHIER="$dossier_temp/rangetout.log"

ecrire_journal MOVE /a/photo.jpg /a/Images/photo.jpg
ecrire_journal MOVE /a/cours.pdf /a/Documents/cours.pdf
verifier "2" "$(wc -l < "$JOURNAL_FICHIER" | tr -d ' ')"

# Format AAAAMMJJ-HHMMSS|MOVE|source|destination
ligne=$(head -n 1 "$JOURNAL_FICHIER")
case "$ligne" in
    [0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9][0-9][0-9]'|MOVE|/a/photo.jpg|/a/Images/photo.jpg')
        verifier "ok" "ok" ;;
    *)
        verifier "ok" "format incorrect : $ligne" ;;
esac

ecrire_journal MOVE "/a/mauvais|nom" /b 2>/dev/null
verifier "1" "$?"
verifier "2" "$(wc -l < "$JOURNAL_FICHIER" | tr -d ' ')"

verifier "Déplacé" "$(traduire_action MOVE)"

if [ -n "$dossier_temp" ] && [ -d "$dossier_temp" ]; then
    rm -rf "$dossier_temp"
fi