#!/bin/sh
# rangetout.sh : assistant de rangement, de sauvegarde et de nettoyage de fichiers.

DIR=$(cd "$(dirname "$0")" && pwd)
TYPES_CONF="$DIR/../data/types.conf"
JOURNAL_FICHIER="${RANGETOUT_JOURNAL:-$DIR/../rangetout.log}"
RANGETOUT_CORBEILLE="${RANGETOUT_CORBEILLE:-$HOME/.rangetout_corbeille}"


. "$DIR/../lib/format.sh"
. "$DIR/../lib/config.sh"
. "$DIR/../lib/fichiers.sh"
. "$DIR/../lib/journal.sh"
. "$DIR/../lib/validation.sh"
. "$DIR/../lib/inventaire.sh"
. "$DIR/../lib/ranger.sh"
. "$DIR/../lib/interface.sh"
. "$DIR/../lib/sauvegarde.sh"  
. "$DIR/../lib/corbeille.sh"       
. "$DIR/../lib/nettoyage.sh"
usage() {
    afficher_aide >&2
}

if [ "$1" = "-y" ]; then
    RANGETOUT_OUI=1
    shift
fi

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
    aide|-h|--help)
        afficher_aide
        exit 0
        ;;
    sauvegarder)
        commande_sauvegarder "$@"
        exit $?
        ;;
    corbeille)
        commande_corbeille "$@"
        exit $?
        ;;
    restaurer)
   	 commande_restaurer "$@"
        exit $?
        ;;
    nettoyer)
        commande_nettoyer "$@"
        exit $?
        ;;
    *)
        echo "Erreur : commande inconnue '$commande'" >&2
        usage
        exit 1
        ;;
esac
