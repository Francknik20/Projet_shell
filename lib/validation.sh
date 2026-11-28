#!/bin/sh
# Vérifie le nombre d'arguments.
# Usage : verifier_nb_arguments attendu reel   (ex. verifier_nb_arguments 1 "$#")
verifier_nb_arguments() {
    if [ "$1" -ne "$2" ]; then
        echo "Erreur : $2 argument(s) reçu(s), $1 attendu(s)" >&2
        return 1
    fi
    return 0
}

# Vérifie qu'un chemin est un dossier existant et lisible.
verifier_dossier() {
    if [ -z "$1" ]; then
        echo "Erreur : aucun dossier indiqué" >&2
        return 2
    fi
    if [ ! -e "$1" ]; then
        echo "Erreur : '$1' n'existe pas" >&2
        return 2
    fi
    if [ ! -d "$1" ]; then
        echo "Erreur : '$1' n'est pas un dossier" >&2
        return 2
    fi
    if [ ! -r "$1" ] || [ ! -x "$1" ]; then
        echo "Erreur : '$1' n'est pas accessible en lecture" >&2
        return 2
    fi
    return 0
}
