#!/bin/sh
# config.sh : lecture de la configuration des types de fichiers (types.conf).

# Vérifie que le fichier de configuration existe et est lisible.
verifier_config() {
    if [ -z "$TYPES_CONF" ] || [ ! -f "$TYPES_CONF" ] || [ ! -r "$TYPES_CONF" ]; then
        echo "config : fichier de configuration introuvable ou illisible : '$TYPES_CONF'" >&2
        return 1
    fi
    return 0
}

# Affiche l'extension en minuscules.
en_minuscules() {
    echo "$1" | tr '[:upper:]' '[:lower:]'
}

# Affiche la catégorie d'une extension (Autres si inconnue ou vide).
categorie_pour_extension() {
    verifier_config || return 1

    extension_cherchee=$(en_minuscules "$1")

    if [ -z "$extension_cherchee" ]; then
        echo "Autres"
        return 0
    fi

    while IFS=: read -r nom_categorie liste_extensions; do
        for extension in $liste_extensions; do
            if [ "$extension" = "$extension_cherchee" ]; then
                echo "$nom_categorie"
                return 0
            fi
        done
    done < "$TYPES_CONF"

    echo "Autres"
}
