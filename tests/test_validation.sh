#!/bin/sh
# Teste lib/validation.sh. Utilisable depuis n'importe quel dossier.
DIR=$(cd "$(dirname "$0")" && pwd)
. "$DIR/../lib/validation.sh"

verifier() {
    if [ "$1" = "$2" ]; then
        echo "OK     : $2"
    else
        echo "ECHEC  : attendu '$1', obtenu '$2'" >&2
    fi
}

dossier_temp=$(mktemp -d) || exit 1
touch "$dossier_temp/fichier.txt"

verifier_nb_arguments 1 1 2>/dev/null;  verifier "0" "$?"
verifier_nb_arguments 1 3 2>/dev/null;  verifier "1" "$?"
verifier_dossier "$dossier_temp" 2>/dev/null;              verifier "0" "$?"
verifier_dossier "$dossier_temp/absent" 2>/dev/null;       verifier "2" "$?"
verifier_dossier "$dossier_temp/fichier.txt" 2>/dev/null;  verifier "2" "$?"
verifier_dossier "" 2>/dev/null;                           verifier "2" "$?"

if [ -n "$dossier_temp" ] && [ -d "$dossier_temp" ]; then
    rm -rf "$dossier_temp"
fi