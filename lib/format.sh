# Divise $1 (octets) par $2 et affiche le résultat avec 1 décimale
# et une virgule : diviser_en_virgule 44359680 1048576 -> 42,3
diviser_en_virgule() {
    LC_ALL=C awk -v n="$1" -v d="$2" 'BEGIN { printf "%.1f", n / d }' | tr '.' ','
}

# Affiche une taille en octets sous forme lisible.
# Usage : taille_lisible 44359680   ->   42,3 Mo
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