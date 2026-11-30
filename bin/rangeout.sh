#!/bin/sh
# rangetout.sh : assistant de rangement, de sauvegarde et de nettoyage de fichiers.

DIR=$(cd "$(dirname "$0")" && pwd)
TYPES_CONF="$DIR/../data/types.conf"
JOURNAL_FICHIER="${RANGETOUT_JOURNAL:-$DIR/../rangetout.log}"

. "$DIR/../lib/format.sh"
. "$DIR/../lib/config.sh"
. "$DIR/../lib/fichiers.sh"
. "$DIR/../lib/journal.sh"
. "$DIR/../lib/validation.sh"
. "$DIR/../lib/inventaire.sh"
. "$DIR/../lib/ranger.sh"

usage() {
    cat >&2 <<EOF
Usage : $0 <commande> [arguments]
Commandes :
  inventaire <dossier>    état du dossier (catégories, tailles)
EOF
}

if [ $# -lt 1 ]; then
    usage
    exit 1
fi

commande=$1
shift

case "$commande" in
    inventaire)
        commande_inventaire "$@"
        exit $?
        ;;
    ranger|historique)
        echo "Commande '$commande' pas encore implémentée" >&2
        exit 3
        ;;
    *)
        echo "Erreur : commande inconnue '$commande'" >&2
        usage
        exit 1
        ;;
esac