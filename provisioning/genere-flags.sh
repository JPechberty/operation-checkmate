#!/usr/bin/env bash
# Genere un jeton unique par equipe. A garder cote arbitre : c'est la reference
# pour valider une capture. Passer ensuite chaque flag a provision-equipe.sh.
#
#   ./genere-flags.sh A B            # une ligne par equipe
#   ./genere-flags.sh A B C D        # autant d'equipes que voulu
set -euo pipefail

[ "$#" -ge 1 ] || { echo "usage: genere-flags.sh <EQUIPE> [EQUIPE...]"; exit 1; }

for E in "$@"; do
    jeton="$(head -c6 /dev/urandom | od -An -tx1 | tr -d ' \n')"
    printf 'Equipe %s : FLAG{%s-%s}\n' "$E" "$E" "$jeton"
done
