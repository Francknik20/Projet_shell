#!/bin/sh
# inventaire.sh : commande "inventaire" de rangetout (état d'un dossier).

nettoyer_travail() {
    if [ -n "$dossier_travail" ] && [ -d "$dossier_travail" ]; then
        rm -rf "$dossier_travail"
    fi
}

# Usage : collecter_donnees dossier fichier_sortie
collecter_donnees() {
    : > "$2"
    find "$1" -maxdepth 1 -type f > "$2.liste"
    while IFS= read -r chemin_fichier; do
        nom_fichier=$(basename "$chemin_fichier")
        extension_fichier=$(extension_de "$nom_fichier")
        categorie_fichier=$(categorie_pour_extension "$extension_fichier") || return 1
        taille_fichier=$(taille_octets "$chemin_fichier") || continue
        printf '%s|%s|%s\n' "$categorie_fichier" "$taille_fichier" "$nom_fichier" >> "$2"
    done < "$2.liste"
}

# Affiche "nombre octets" pour une catégorie (toutes si le nom est vide).
# Usage : resumer_donnees categorie fichier_donnees
resumer_donnees() {
    awk -F'|' -v categorie="$1" '
        categorie == "" || $1 == categorie { nombre++; octets += $2 }
        END { print nombre + 0, octets + 0 }' "$2"
}

# Affiche la ligne d'une catégorie : "Images : 18 fichier(s) 42,3 Mo".
# Usage : afficher_categorie categorie fichier_donnees
afficher_categorie() {
    resume=$(resumer_donnees "$1" "$2")
    nombre_fichiers=${resume% *}
    total_octets=${resume#* }
    echo "$1 : $nombre_fichiers fichier(s) $(taille_lisible "$total_octets")"
}

# Affiche la ligne des 3 plus gros fichiers.
# Usage : afficher_plus_gros fichier_donnees
afficher_plus_gros() {
    LC_ALL=C sort -t'|' -k2,2nr "$1" | head -n 3 > "$1.gros"
    liste_gros=""
    while IFS='|' read -r categorie_gros taille_gros nom_gros; do
        element_gros="$nom_gros ($(taille_lisible "$taille_gros"))"
        if [ -z "$liste_gros" ]; then
            liste_gros=$element_gros
        else
            liste_gros="$liste_gros, $element_gros"
        fi
    done < "$1.gros"
    echo "Les 3 plus gros : $liste_gros"
}

# Affiche le nombre de fichiers modifiés il y a plus de 30 jours.
afficher_anciens() {
    nombre_anciens=$(find "$1" -maxdepth 1 -type f -mtime +30 | wc -l)
    echo "Fichiers de plus de 30 jours : $((nombre_anciens))"
}

# Affiche l'inventaire complet à partir des données collectées.
afficher_inventaire() {
    while IFS=: read -r nom_categorie reste_ligne; do
        if [ -n "$nom_categorie" ]; then
            afficher_categorie "$nom_categorie" "$2"
        fi
    done < "$TYPES_CONF"
    afficher_categorie "Autres" "$2"

    resume=$(resumer_donnees "" "$2")
    echo "Total : ${resume% *} fichier(s), $(taille_lisible "${resume#* }")"
    afficher_plus_gros "$2"
    afficher_anciens "$1"
}

commande_inventaire() {
    verifier_nb_arguments 1 "$#" || return 1
    verifier_dossier "$1" || return 2
    verifier_config || return 3

    dossier_travail=$(mktemp -d) || return 3
    trap nettoyer_travail EXIT
    trap 'nettoyer_travail; exit 1' INT TERM

    fichier_donnees="$dossier_travail/donnees"
    statut_inventaire=0
    if ! collecter_donnees "$1" "$fichier_donnees"; then
        statut_inventaire=3
    elif [ ! -s "$fichier_donnees" ]; then
        echo "Aucun fichier dans $1"
    else
        afficher_inventaire "$1" "$fichier_donnees"
    fi

    nettoyer_travail
    trap - EXIT INT TERM
    return "$statut_inventaire"
}