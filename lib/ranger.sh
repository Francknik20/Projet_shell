#!/bin/sh
# ranger.sh : commande "ranger" de rangetout.
# Range les fichiers du premier niveau d'un dossier dans des sous-dossiers
# par catégorie. Option -n : simulation (rien n'est déplacé ni journalisé).
nettoyer_ranger() {
    if [ -n "$dossier_travail_ranger" ] && [ -d "$dossier_travail_ranger" ]; then
        rm -rf "$dossier_travail_ranger"
    fi
}

# Traite un fichier : calcule sa destination, puis simule ou déplace.
traiter_fichier() {
    nom_a_ranger=$(basename "$2")
    extension_a_ranger=$(extension_de "$nom_a_ranger")
    categorie_a_ranger=$(categorie_pour_extension "$extension_a_ranger") || return 1
    dossier_categorie="$1/$categorie_a_ranger"

    nom_final=$(nom_sans_collision_dans "$dossier_categorie" "$nom_a_ranger") || return 1
    destination="$dossier_categorie/$nom_final"

    message_collision=""
    if [ "$nom_final" != "$nom_a_ranger" ]; then
        message_collision=" (un fichier du même nom existe déjà)"
    fi

    if [ "$3" -eq 1 ]; then
        echo "[simulation] $nom_a_ranger -> $categorie_a_ranger/$nom_final$message_collision"
        echo "$destination" >> "$FICHIER_RESERVATIONS"
    else
        mkdir -p "$dossier_categorie" || {
            echo "Erreur : impossible de créer '$dossier_categorie'" >&2
            return 1
        }
        if mv -n -- "$2" "$destination"; then
            echo "$destination" >> "$FICHIER_RESERVATIONS"
            ecrire_journal MOVE "$2" "$destination" || return 1
        else
            echo "Erreur : déplacement impossible de '$2'" >&2
            return 1
        fi
    fi
    echo "$categorie_a_ranger" >> "$dossier_travail_ranger/categories"
    compteur_fichiers=$((compteur_fichiers + 1))
    return 0
}

# Comme nom_sans_collision, mais le dossier de catégorie peut ne pas exister
# encore (cas normal en simulation ou au premier passage).
# Usage : nom_sans_collision_dans dossier nom
nom_sans_collision_dans() {
    if [ -d "$1" ]; then
        nom_sans_collision "$1" "$2"
        return $?
    fi
    # Dossier absent : seules les réservations peuvent entrer en collision.
    dossier_provisoire=$(mktemp -d "$dossier_travail_ranger/dossier.XXXXXX") || return 1
    nom_sans_collision_reserve "$1" "$2" "$dossier_provisoire"
}
# Variante utilisée quand le dossier cible n'existe pas
nom_sans_collision_reserve() {
    extension_nom=$(extension_de "$2")
    if [ -n "$extension_nom" ]; then
        base_nom=${2%.*}
        suffixe=".$extension_nom"
    else
        base_nom=$2
        suffixe=""
    fi
    candidat=$2
    compteur=1
    while chemin_occupe "$1/$candidat"; do
        candidat="$base_nom-$compteur$suffixe"
        compteur=$((compteur + 1))
    done
    echo "$candidat"
}

# Affiche le message final.
# Usage : afficher_bilan_ranger simulation(0|1)
afficher_bilan_ranger() {
    nombre_categories=$(sort -u "$dossier_travail_ranger/categories" 2>/dev/null | wc -l)
    nombre_categories=$((nombre_categories))
    if [ "$1" -eq 1 ]; then
        echo "Simulation terminée : $compteur_fichiers fichier(s) seraient déplacé(s), aucun fichier modifié."
    else
        echo "$compteur_fichiers fichier(s) déplacé(s) dans $nombre_categories dossier(s)."
    fi
}

# Commande "ranger".
commande_ranger() {
    simulation=0
    OPTIND=1
    while getopts n option; do
        case "$option" in
            n) simulation=1 ;;
            *) echo "Usage : ranger [-n] <dossier>" >&2; return 1 ;;
        esac
    done
    shift $((OPTIND - 1))

    verifier_nb_arguments 1 "$#" || return 1
    verifier_dossier "$1" || return 2
    verifier_config || return 3

    dossier_travail_ranger=$(mktemp -d) || return 3
    trap nettoyer_ranger EXIT
    trap 'nettoyer_ranger; exit 1' INT TERM

    FICHIER_RESERVATIONS="$dossier_travail_ranger/reservations"
    : > "$FICHIER_RESERVATIONS"
    : > "$dossier_travail_ranger/categories"
    find "$1" -maxdepth 1 -type f > "$dossier_travail_ranger/liste"

    compteur_fichiers=0
    statut_ranger=0
    while IFS= read -r chemin_a_traiter; do
        if ! traiter_fichier "$1" "$chemin_a_traiter" "$simulation"; then
            statut_ranger=3
        fi
    done < "$dossier_travail_ranger/liste"

    if [ "$compteur_fichiers" -eq 0 ] && [ "$statut_ranger" -eq 0 ]; then
        echo "Aucun fichier à ranger dans $1"
    else
        afficher_bilan_ranger "$simulation"
    fi

    nettoyer_ranger
    trap - EXIT INT TERM
    FICHIER_RESERVATIONS=""
    return "$statut_ranger"
}