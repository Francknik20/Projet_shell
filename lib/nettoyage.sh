#!/bin/sh
# nettoyage.sh : commande "nettoyer" de rangetout.
# Met à la corbeille (jamais de suppression) les fichiers du premier niveau
# d'un dossier qui sont : temporaires (.tmp), vides, ou plus vieux que N jours.

# Supprime le dossier de travail temporaire (avec garde-fou).
nettoyer_travail_nettoyage() {
    if [ -n "$dossier_travail_nettoyage" ] && [ -d "$dossier_travail_nettoyage" ]; then
        rm -rf "$dossier_travail_nettoyage"
    fi
}

# Affiche le nombre de lignes d'un fichier.
# Usage : compter_lignes fichier
compter_lignes() {
    nombre_lignes=$(wc -l < "$1")
    echo $((nombre_lignes))
}

# Écrit les listes de candidats dans le dossier de travail.
# Usage : lister_candidats dossier_absolu jours
# Produit : temporaires, vides, anciens, tous (dédoublonnés).
lister_candidats() {
    find "$1" -maxdepth 1 -type f -iname '*.tmp' | LC_ALL=C sort > "$dossier_travail_nettoyage/temporaires"
    find "$1" -maxdepth 1 -type f -size 0 | LC_ALL=C sort > "$dossier_travail_nettoyage/vides"
    find "$1" -maxdepth 1 -type f -mtime +"$2" | LC_ALL=C sort > "$dossier_travail_nettoyage/anciens"
    cat "$dossier_travail_nettoyage/temporaires" \
        "$dossier_travail_nettoyage/vides" \
        "$dossier_travail_nettoyage/anciens" \
        | LC_ALL=C sort -u > "$dossier_travail_nettoyage/tous"
}

# Met à la corbeille tous les fichiers de la liste.
# Usage : deplacer_candidats fichier_liste
# Positionne nombre_deplaces, octets_liberes et retourne 3 si une erreur a eu lieu.
deplacer_candidats() {
    nombre_deplaces=0
    octets_liberes=0
    statut_deplacement=0
    while IFS= read -r chemin_candidat; do
        taille_candidat=$(taille_octets "$chemin_candidat" 2>/dev/null) || taille_candidat=0
        if mettre_a_la_corbeille "$chemin_candidat"; then
            nombre_deplaces=$((nombre_deplaces + 1))
            octets_liberes=$((octets_liberes + taille_candidat))
        else
            statut_deplacement=3
        fi
    done < "$1"
    return "$statut_deplacement"
}

# Commande "nettoyer".
# Usage : commande_nettoyer dossier jours
commande_nettoyer() {
    verifier_nb_arguments 2 "$#" || return 1
    verifier_dossier "$1" || return 2
    verifier_entier_positif "$2" "le nombre de jours" || return 1

    dossier_a_nettoyer=$(cd "$1" && pwd) || return 2
    if [ -n "$RANGETOUT_CORBEILLE" ] && [ -d "$RANGETOUT_CORBEILLE" ]; then
        corbeille_absolue=$(cd "$RANGETOUT_CORBEILLE" && pwd)
        if [ "$dossier_a_nettoyer" = "$corbeille_absolue" ]; then
            echo "Erreur : le dossier à nettoyer ne peut pas être la corbeille" >&2
            return 1
        fi
    fi

    dossier_travail_nettoyage=$(mktemp -d) || return 3
    trap nettoyer_travail_nettoyage EXIT
    trap 'nettoyer_travail_nettoyage; exit 1' INT TERM

    lister_candidats "$dossier_a_nettoyer" "$2"
    nombre_temporaires=$(compter_lignes "$dossier_travail_nettoyage/temporaires")
    nombre_vides=$(compter_lignes "$dossier_travail_nettoyage/vides")
    nombre_anciens=$(compter_lignes "$dossier_travail_nettoyage/anciens")
    nombre_total=$(compter_lignes "$dossier_travail_nettoyage/tous")

    statut_nettoyage=0
    if [ "$nombre_total" -eq 0 ]; then
        echo "Rien à nettoyer dans $dossier_a_nettoyer"
    else
        echo "Fichiers temporaires : $nombre_temporaires Fichiers vides : $nombre_vides Fichiers de plus de $2 jours : $nombre_anciens"
        if confirmer "Mettre ces $nombre_total fichier(s) à la corbeille ?"; then
            deplacer_candidats "$dossier_travail_nettoyage/tous" || statut_nettoyage=3
            echo "$nombre_deplaces fichier(s) mis à la corbeille, $(taille_lisible "$octets_liberes") libérés."
        else
            echo "Opération annulée, rien n'a été modifié."
        fi
    fi

    nettoyer_travail_nettoyage
    trap - EXIT INT TERM
    return "$statut_nettoyage"
}
