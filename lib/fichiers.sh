#!/bin/sh
# fichiers.sh : utilitaires sur les fichiers (extension, taille, nom sans collision).
#   - extension_de       : photo.JPG -> JPG
#   - taille_octets      : chemin    -> nombre d'octets
#   - chemin_occupe      : chemin    -> occupé (disque ou réservé) ou libre
#   - nom_sans_collision : dossier + nom -> nom libre dans ce dossier
# Variable facultative : FICHIER_RESERVATIONS = fichier listant des destinations
#   déjà attribuées (utilisé par ranger, y compris en simulation).
# Bibliothèque à charger avec : . ./lib/fichiers.sh
# Codes de retour : 0 = succès, 1 = argument invalide (message sur stderr).

# Affiche l'extension d'un nom de fichier (vide s'il n'y en a pas).
# Règle : un nom caché sans autre point (.bashrc) ou finissant par un point
# n'a pas d'extension.
# Usage : extension_de photo.JPG   ->   JPG
extension_de() {
    case "$1" in
        .*.*|[!.]*.*)
            extension_trouvee=${1##*.}
            ;;
        *)
            extension_trouvee=""
            ;;
    esac
    echo "$extension_trouvee"
}

# Affiche la taille en octets d'un fichier.
# Usage : taille_octets chemin/fichier   ->   44359680
taille_octets() {
    if [ ! -f "$1" ] || [ ! -r "$1" ]; then
        echo "taille_octets : fichier introuvable ou illisible : '$1'" >&2
        return 1
    fi
    echo $(( $(wc -c < "$1") ))
}

# Teste si un chemin est déjà occupé (fichier, dossier ou lien, même cassé)
# ou déjà réservé dans le fichier $FICHIER_RESERVATIONS (facultatif).
# Usage : chemin_occupe chemin   (code 0 si occupé, 1 sinon)
chemin_occupe() {
    if [ -e "$1" ] || [ -L "$1" ]; then
        return 0
    fi
    if [ -n "$FICHIER_RESERVATIONS" ] && [ -f "$FICHIER_RESERVATIONS" ]; then
        grep -Fqx -- "$1" "$FICHIER_RESERVATIONS" && return 0
    fi
    return 1
}

# Affiche un nom de fichier libre dans un dossier (qui peut ne pas exister
# encore : c'est le cas d'un dossier de catégorie pas encore créé).


nom_sans_collision() {
    if [ $# -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then
        echo "nom_sans_collision : usage : nom_sans_collision dossier nom" >&2
        return 1
    fi

    dossier_cible=$1
    nom_initial=$2

    if ! chemin_occupe "$dossier_cible/$nom_initial"; then
        echo "$nom_initial"
        return 0
    fi

    extension_nom=$(extension_de "$nom_initial")
    if [ -n "$extension_nom" ]; then
        base_nom=${nom_initial%.*}
        suffixe=".$extension_nom"
    else
        base_nom=$nom_initial
        suffixe=""
    fi

    compteur=1
    while chemin_occupe "$dossier_cible/$base_nom-$compteur$suffixe"; do
        compteur=$((compteur + 1))
    done
    echo "$base_nom-$compteur$suffixe"
}