#!/bin/sh
# Teste la commande sauvegarder avec des dossiers temporaires.
DIR=$(cd "$(dirname "$0")" && pwd)
RANGETOUT="$DIR/../bin/rangetout.sh"

verifier() {
    if [ "$1" = "$2" ]; then
        echo "OK     : $2"
    else
        echo "ECHEC  : attendu '$1', obtenu '$2'" >&2
    fi
}

dossier_temp=$(mktemp -d) || exit 1
RANGETOUT_JOURNAL="$dossier_temp/test.log"
export RANGETOUT_JOURNAL
source="$dossier_temp/Documents"
destination="$dossier_temp/Sauvegardes"
mkdir -p "$source"
printf 'contenu' > "$source/a.txt"

sortie=$(sh "$RANGETOUT" sauvegarder "$source" "$destination" 5)
verifier "0" "$?"
verifier "1" "$(ls "$destination" | wc -l | tr -d ' ')"
verifier "1" "$(echo "$sortie" | grep -c '^Archive créée : ')"
verifier "Rotation : 0 ancienne(s) archive(s) supprimée(s), 1 conservée(s)" \
         "$(echo "$sortie" | grep '^Rotation')"

# Contenu de l'archive : chemins relatifs
verifier "Documents/a.txt" "$(tar -tzf "$destination"/Documents_*.tar.gz | grep 'a.txt')"

# Rotation : fausses archives anciennes + un fichier étranger à ne pas toucher
touch "$destination/Documents_2020-01-01_10h00.tar.gz"
touch "$destination/Documents_2021-01-01_10h00.tar.gz"
touch "$destination/Documents_2022-01-01_10h00.tar.gz"
printf 'x' > "$destination/notes.txt"
rm -f "$destination"/Documents_"$(date +%Y)"-*.tar.gz
sortie=$(sh "$RANGETOUT" sauvegarder "$source" "$destination" 2)
verifier "Rotation : 2 ancienne(s) archive(s) supprimée(s), 2 conservée(s)" \
         "$(echo "$sortie" | grep '^Rotation')"
verifier "0" "$(ls "$destination" | grep -c '2020\|2021')"
verifier "1" "$(ls "$destination" | grep -c '^notes.txt$')"

# Erreurs
sh "$RANGETOUT" sauvegarder "$source" "$destination" 0 2>/dev/null
verifier "1" "$?"
sh "$RANGETOUT" sauvegarder "$source" "$destination" abc 2>/dev/null
verifier "1" "$?"
sh "$RANGETOUT" sauvegarder "$dossier_temp/absent" "$destination" 3 2>/dev/null
verifier "2" "$?"
sh "$RANGETOUT" sauvegarder "$source" "$source/sous" 3 2>/dev/null
verifier "1" "$?"
sh "$RANGETOUT" sauvegarder "$source" 2>/dev/null
verifier "1" "$?"

if [ -n "$dossier_temp" ] && [ -d "$dossier_temp" ]; then
    rm -rf "$dossier_temp"
fi
