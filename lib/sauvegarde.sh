#!/bin/sh

# sauvegarde.sh : commande "sauvegarder" de rangetout.
# Usage : verifier_entier_positif valeur nom_du_parametre
verifier_entier_positif() {
    case "$1" in
        ''|*[!0-9]*|0*)
            echo "Erreur : $2 doit être un entier strictement positif (reçu : '$1')" >&2
            return 1
            ;;
    esac
    return 0
}

# Vérifie que la destination n'est ni la source ni dans la source.
# Usage : verifier_destination_sure source_absolue destination_absolue
verifier_destination_sure() {
    case "$2/" in
        "$1"/*)
            echo "Erreur : la destination ne doit pas être dans le dossier à sauvegarder" >&2
            return 1
            ;;
    esac
    return 0
}

# Affiche le nom d'archive daté.
# Usage : nom_archive Documents   ->   Documents_2026-10-09_10h15.tar.gz
nom_archive() {
    echo "$1_$(date +%Y-%m-%d_%Hh%M).tar.gz"
}

# Crée l'archive.
# Usage : creer_archive dossier_source_absolu fichier_archive
creer_archive() {
    dossier_parent=$(dirname "$1")
    nom_dossier=$(basename "$1")
    if ! tar -czf "$2" -C "$dossier_parent" "$nom_dossier"; then
        echo "Erreur : la création de l'archive a échoué" >&2
        rm -f "$2"
        return 1
    fi
    return 0
}

# Supprime les archives les plus anciennes au-delà de $3.
# Seuls les fichiers "<nom>_*.tar.gz" du dossier sont concernés.
# Usage : rotation_archives dossier_destination nom_source conserver
# Positionne nombre_supprimees et nombre_conservees.
rotation_archives() {
    liste_archives="$dossier_travail_sauvegarde/archives"
    find "$1" -maxdepth 1 -type f -name "$2_*.tar.gz" | LC_ALL=C sort > "$liste_archives"
    total_archives=$(wc -l < "$liste_archives")
    total_archives=$((total_archives))

    nombre_supprimees=0
    a_supprimer=$((total_archives - $3))
    if [ "$a_supprimer" -gt 0 ]; then
        head -n "$a_supprimer" "$liste_archives" > "$liste_archives.suppr"
        while IFS= read -r ancienne_archive; do
            if rm -f -- "$ancienne_archive"; then
                ecrire_journal DELETE "$ancienne_archive" "-" || true
                nombre_supprimees=$((nombre_supprimees + 1))
            else
                echo "Erreur : suppression impossible de '$ancienne_archive'" >&2
            fi
        done < "$liste_archives.suppr"
    fi
    nombre_conservees=$((total_archives - nombre_supprimees))
}

# Supprime le dossier de travail temporaire (avec garde-fou).
nettoyer_sauvegarde() {
    if [ -n "$dossier_travail_sauvegarde" ] && [ -d "$dossier_travail_sauvegarde" ]; then
        rm -rf "$dossier_travail_sauvegarde"
    fi
}

# Commande "sauvegarder".
# Usage : commande_sauvegarder source destination nombre
commande_sauvegarder() {
    verifier_nb_arguments 3 "$#" || return 1
    verifier_dossier "$1" || return 2
    verifier_entier_positif "$3" "le nombre d'archives à conserver" || return 1

    if [ ! -d "$2" ]; then
        mkdir -p "$2" || {
            echo "Erreur : impossible de créer '$2'" >&2
            return 3
        }
    fi
    verifier_dossier "$2" || return 2
    if [ ! -w "$2" ]; then
        echo "Erreur : '$2' n'est pas accessible en écriture" >&2
        return 2
    fi

    source_absolue=$(cd "$1" && pwd) || return 2
    destination_absolue=$(cd "$2" && pwd) || return 2
    verifier_destination_sure "$source_absolue" "$destination_absolue" || return 1

    nom_source=$(basename "$source_absolue")
    fichier_archive="$destination_absolue/$(nom_archive "$nom_source")"
    if [ -e "$fichier_archive" ]; then
        echo "Erreur : '$fichier_archive' existe déjà (réessayez dans une minute)" >&2
        return 3
    fi

    dossier_travail_sauvegarde=$(mktemp -d) || return 3
    trap nettoyer_sauvegarde EXIT
    trap 'nettoyer_sauvegarde; exit 1' INT TERM

    statut_sauvegarde=0
    if creer_archive "$source_absolue" "$fichier_archive"; then
        taille_archive=$(taille_octets "$fichier_archive") || taille_archive=0
        echo "Archive créée : $fichier_archive ($(taille_lisible "$taille_archive"))"
        ecrire_journal BACKUP "$source_absolue" "$fichier_archive" || true
        rotation_archives "$destination_absolue" "$nom_source" "$3"
        echo "Rotation : $nombre_supprimees ancienne(s) archive(s) supprimée(s), $nombre_conservees conservée(s)"
    else
        statut_sauvegarde=3
    fi

    nettoyer_sauvegarde
    trap - EXIT INT TERM
    return "$statut_sauvegarde"
}