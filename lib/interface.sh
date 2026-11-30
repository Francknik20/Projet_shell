#!/bin/sh
# interface.sh : fonctions d'interaction avec l'utilisateur.
#   - confirmer     : pose une question o/n (refus par défaut)
#   - afficher_aide : affiche l'usage complet de rangetout
# Variable facultative : RANGETOUT_OUI=1 répond automatiquement "oui"
#   (utilisé par l'option -y et par les tests).
# Bibliothèque à charger avec : . ./lib/interface.sh
# Codes de retour de confirmer : 0 = oui, 1 = non (ou réponse invalide, fin de saisie).

# Pose une question et attend o ou n.
# Usage : confirmer "Mettre ces 17 fichier(s) à la corbeille ?"
confirmer() {
    if [ "$RANGETOUT_OUI" = "1" ]; then
        return 0
    fi
    printf '%s (o/n) ' "$1"
    reponse=""
    read -r reponse || reponse=""
    case "$reponse" in
        o|O) return 0 ;;
        *)   return 1 ;;
    esac
}

# Affiche l'aide complète sur la sortie standard.
# Usage : afficher_aide
afficher_aide() {
    cat <<EOF
Usage : rangetout.sh [-y] <commande> [arguments]

Commandes :
  inventaire <dossier>                       état du dossier (catégories, tailles)
  ranger [-n] <dossier>                      range le dossier (-n : simulation)
  historique [dossier]                       actions enregistrées, en clair
  sauvegarder <source> <dest> <nombre>       archive datée, garde les <nombre> plus récentes
  nettoyer <dossier> <jours>                 met à la corbeille .tmp, fichiers vides, anciens
  corbeille                                  nombre de fichiers et taille de la corbeille
  corbeille lister                           noms des fichiers de la corbeille
  corbeille vider                            vide définitivement la corbeille
  restaurer <nom>                            remet un fichier de la corbeille à son origine
  aide                                       affiche ce message

Option :
  -y    répond oui à toutes les confirmations (scripts, tests)

Codes de sortie : 0 succès, 1 usage, 2 dossier invalide, 3 erreur d'exécution.
EOF
}