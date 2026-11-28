#!/bin/sh
# format.sh : fonctions de mise en forme lisible pour rangetout.
#   - taille_lisible : octets  -> "42,3 Mo"
#   - date_lisible   : AAAAMMJJ-HHMMSS -> "09/10/2026 à 10h15"
# Divise $1 (octets) par $2 et affiche le résultat avec 1 décimale
# et une virgule : diviser_en_virgule 44359680 1048576 -> 42,3
diviser_en_virgule() {
    awk -v octets="$1" -v diviseur="$2" 'BEGIN { printf "%.1f", octets / diviseur }' | tr '.' ','
}

# Affiche une taille en octets sous forme lisible.
taille_lisible() {
    case "$1" in
        ''|*[!0-9]*)
            echo "taille_lisible : nombre d'octets invalide : '$1'" >&2
            return 1
            ;;
    esac

    if [ "$1" -lt 1024 ]; then
        echo "$1 o"
    elif [ "$1" -lt 1048576 ]; then
        echo "$(diviser_en_virgule "$1" 1024) Ko"
    elif [ "$1" -lt 1073741824 ]; then
        echo "$(diviser_en_virgule "$1" 1048576) Mo"
    else
        echo "$(diviser_en_virgule "$1" 1073741824) Go"
    fi
}

# Convertit un horodatage interne en date lisible.
# Usage : date_lisible 20261009-101532   ->   09/10/2026 à 10h15
date_lisible() {
    case "$1" in
        [0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9][0-9][0-9])
            ;;
        *)
            echo "date_lisible : format invalide : '$1'" >&2
            return 1
            ;;
    esac

    annee=$(echo "$1" | cut -c1-4)
    mois=$(echo "$1" | cut -c5-6)
    jour=$(echo "$1" | cut -c7-8)
    heure=$(echo "$1" | cut -c10-11)
    minute=$(echo "$1" | cut -c12-13)

    echo "$jour/$mois/$annee à ${heure}h${minute}"
}