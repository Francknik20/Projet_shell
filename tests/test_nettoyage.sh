#!/bin/sh
# Teste la commande nettoyer avec des dossiers temporaires.
DIR=$(cd "$(dirname "$0")" && pwd)
RANGETOUT="$DIR/../bin/rangetout.sh"

verifier() {
    if [ "$1" = "$2" ]; then
        echo "OK     : $2"
    else
        echo "ECHEC  : attendu '$1', obtenu '$2'" >&2
    fi
}

dossier_temp=$(mktemp -d) || { echo "ECHEC : mktemp" >&2; exit 1; }
RANGETOUT_JOURNAL="$dossier_temp/test.log"
RANGETOUT_CORBEILLE="$dossier_temp/corbeille"
export RANGETOUT_JOURNAL RANGETOUT_CORBEILLE
cible="$dossier_temp/cible"
mkdir -p "$cible"

printf 'abc'  > "$cible/a.tmp"
printf 'x'    > "$cible/b.TMP"
printf 'zz'   > "$cible/old.tmp"
: > "$cible/vide.txt"
printf 'yyyy' > "$cible/old.txt"
printf 'ok'   > "$cible/normal.txt"
touch -t 202001010000 "$cible/old.tmp" "$cible/old.txt"

# Refus : rien ne bouge
sortie=$(echo n | sh "$RANGETOUT" nettoyer "$cible" 30)
verifier "Fichiers temporaires : 3 Fichiers vides : 1 Fichiers de plus de 30 jours : 2" \
         "$(echo "$sortie" | grep '^Fichiers temporaires')"
verifier "6" "$(find "$cible" -type f | wc -l | tr -d ' ')"
verifier "0" "$(find "$RANGETOUT_CORBEILLE" -type f 2>/dev/null | wc -l | tr -d ' ')"

# Acceptation : 5 fichiers (old.tmp compté une seule fois)
sortie=$(sh "$RANGETOUT" -y nettoyer "$cible" 30)
verifier "5 fichier(s) mis à la corbeille, 10 o libérés." "$(echo "$sortie" | tail -n 1)"
verifier "1" "$(find "$cible" -type f | wc -l | tr -d ' ')"
verifier "ok" "$(cat "$cible/normal.txt")"
verifier "5" "$(find "$RANGETOUT_CORBEILLE" -type f | wc -l | tr -d ' ')"
verifier "5" "$(grep -c '|TRASH|' "$RANGETOUT_JOURNAL")"

# Plus rien à nettoyer
verifier "Rien à nettoyer dans $cible" "$(sh "$RANGETOUT" -y nettoyer "$cible" 30)"

# Erreurs
sh "$RANGETOUT" nettoyer "$cible" abc 2>/dev/null; verifier "1" "$?"
sh "$RANGETOUT" nettoyer "$cible" 0 2>/dev/null;   verifier "1" "$?"
sh "$RANGETOUT" nettoyer "$dossier_temp/absent" 30 2>/dev/null; verifier "2" "$?"
sh "$RANGETOUT" nettoyer "$cible" 2>/dev/null;     verifier "1" "$?"
sh "$RANGETOUT" nettoyer "$RANGETOUT_CORBEILLE" 30 2>/dev/null; verifier "1" "$?"

if [ -n "$dossier_temp" ] && [ -d "$dossier_temp" ]; then
    rm -rf "$dossier_temp"
fi
