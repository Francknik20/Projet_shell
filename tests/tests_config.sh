#!/bin/sh
# Teste lib/config.sh. Utilisable depuis n'importe quel dossier.
DIR=$(cd "$(dirname "$0")" && pwd)
TYPES_CONF="$DIR/../data/types.conf"
. "$DIR/../lib/config.sh"

verifier() {
    # $1 = valeur attendue, $2 = valeur obtenue
    if [ "$1" = "$2" ]; then
        echo "OK     : $2"
    else
        echo "ECHEC  : attendu '$1', obtenu '$2'" >&2
    fi
}

verifier "Images"    "$(categorie_pour_extension jpg)"
verifier "Images"    "$(categorie_pour_extension JPG)"
verifier "Documents" "$(categorie_pour_extension pdf)"
verifier "Archives"  "$(categorie_pour_extension tgz)"
verifier "Code"      "$(categorie_pour_extension sh)"
verifier "Videos"    "$(categorie_pour_extension mkv)"
verifier "Autres"    "$(categorie_pour_extension xyz)"
verifier "Autres"    "$(categorie_pour_extension '')"