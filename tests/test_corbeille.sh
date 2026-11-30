#!/bin/sh
# Teste lib/corbeille.sh avec des dossiers temporaires.
DIR=$(cd "$(dirname "$0")" && pwd)
. "$DIR/../lib/format.sh"
. "$DIR/../lib/fichiers.sh"
. "$DIR/../lib/journal.sh"
. "$DIR/../lib/validation.sh"
. "$DIR/../lib/interface.sh"
. "$DIR/../lib/corbeille.sh"

verifier() {
    if [ "$1" = "$2" ]; then
        echo "OK     : $2"
    else
        echo "ECHEC  : attendu '$1', obtenu '$2'" >&2
    fi
}

dossier_temp=$(mktemp -d) || exit 1
JOURNAL_FICHIER="$dossier_temp/test.log"
RANGETOUT_CORBEILLE="$dossier_temp/corbeille"
RANGETOUT_OUI=""
d1="$dossier_temp/d1"
d2="$dossier_temp/d2"
mkdir -p "$d1" "$d2"
printf 'abc'  > "$d1/a.tmp"
printf 'abcd' > "$d2/a.tmp"
printf 'x'    > "$d1/b.tmp"

# Mise à la corbeille avec collision de noms
mettre_a_la_corbeille "$d1/a.tmp"
mettre_a_la_corbeille "$d2/a.tmp"
verifier "non" "$([ -e "$d1/a.tmp" ] && echo oui || echo non)"
verifier "oui" "$([ -f "$RANGETOUT_CORBEILLE/a.tmp" ] && echo oui || echo non)"
verifier "oui" "$([ -f "$RANGETOUT_CORBEILLE/a-1.tmp" ] && echo oui || echo non)"
verifier "Contenu de la corbeille : 2 fichier(s), 7 o" "$(afficher_corbeille)"
verifier "2" "$(grep -c '|TRASH|' "$JOURNAL_FICHIER")"

# Refus de vider
echo n | vider_corbeille > /dev/null
verifier "2" "$(find "$RANGETOUT_CORBEILLE" -type f | wc -l | tr -d ' ')"

# Restauration à l'origine
restaurer_fichier a.tmp > /dev/null
restaurer_fichier a-1.tmp > /dev/null
verifier "abc"  "$(cat "$d1/a.tmp")"
verifier "abcd" "$(cat "$d2/a.tmp")"
verifier "La corbeille est vide." "$(afficher_corbeille)"

# Restauration avec origine déjà occupée : rien n'est écrasé
mettre_a_la_corbeille "$d1/b.tmp"
printf 'new' > "$d1/b.tmp"
restaurer_fichier b.tmp > /dev/null
verifier "new" "$(cat "$d1/b.tmp")"
verifier "x"   "$(cat "$d1/b-1.tmp")"

# Vidage confirmé
mettre_a_la_corbeille "$d1/a.tmp"
RANGETOUT_OUI=1
verifier "Corbeille vidée." "$(vider_corbeille)"
RANGETOUT_OUI=""
verifier "0" "$(find "$RANGETOUT_CORBEILLE" -type f | wc -l | tr -d ' ')"

# Erreurs
restaurer_fichier inexistant 2>/dev/null; verifier "1" "$?"
restaurer_fichier ../x 2>/dev/null;       verifier "1" "$?"
mettre_a_la_corbeille "$d1/absent" 2>/dev/null; verifier "1" "$?"

if [ -n "$dossier_temp" ] && [ -d "$dossier_temp" ]; then
    rm -rf "$dossier_temp"
fi
