#!/bin/sh
# fichiers.sh : utilitaires sur les fichiers (extension, taille, nom sans collision).
# Bibliothèque à charger avec : . ./lib/fichiers.sh

# Affiche l'extension d'un nom de fichier (vide s'il n'y en a pas).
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
taille_octets() {
    if [ ! -f "$1" ] || [ ! -r "$1" ]; then
        echo "taille_octets : fichier introuvable ou illisible : '$1'" >&2
        return 1
    fi
    echo $(( $(wc -c < "$1") ))
}

# Teste si un chemin est déjà occupé (fichier, dossier ou lien, même cassé).
chemin_occupe() {
    [ -e "$1" ] || [ -L "$1" ]
}

# Affiche un nom de fichier libre dans un dossier.
nom_sans_collision() {
    if [ $# -ne 2 ] || [ ! -d "$1" ]; then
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