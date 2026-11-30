#!/bin/sh
# journal.sh : écriture du journal technique de rangetout et traduction des actions.
# Affiche l'horodatage interne courant.
horodatage() {
    date +%Y%m%d-%H%M%S
}

# Ajoute une ligne au journal (en ajout, jamais d'écrasement).
ecrire_journal() {
    if [ $# -ne 3 ]; then
        echo "ecrire_journal : usage : ecrire_journal ACTION source destination" >&2
        return 1
    fi
    if [ -z "$JOURNAL_FICHIER" ]; then
        echo "ecrire_journal : JOURNAL_FICHIER n'est pas défini" >&2
        return 1
    fi

    # Le caractère | sert de séparateur : on le refuse dans les chemins.
    case "$1$2$3" in
        *'|'*)
            echo "ecrire_journal : le caractère '|' est interdit dans les noms" >&2
            return 1
            ;;
    esac

    printf '%s|%s|%s|%s\n' "$(horodatage)" "$1" "$2" "$3" >> "$JOURNAL_FICHIER" || {
        echo "ecrire_journal : écriture impossible dans '$JOURNAL_FICHIER'" >&2
        return 1
    }
}

# Traduit un code d'action interne en mot lisible.
traduire_action() {
    case "$1" in
        MOVE) echo "Déplacé" ;;
        *)    echo "$1" ;;
    esac

    traduire_action() {
    case "$1" in
        MOVE)    echo "Déplacé" ;;
        BACKUP)  echo "Sauvegardé" ;;
        DELETE)  echo "Supprimé" ;;
        TRASH)   echo "Mis à la corbeille" ;;
        RESTORE) echo "Restauré" ;;
        EMPTY)   echo "Corbeille vidée" ;;
        *)       echo "$1" ;;
    esac
}
}
