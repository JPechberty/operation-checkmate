#!/usr/bin/env bash
# Applique TOUTES les features (01 -> 04) dans l'ordre sur une machine equipe
# deployee avec la version d'hier, SANS reprovisionner.
#
# A lancer EN ROOT, EN LOCAL sur chaque machine, de preference AVANT que les
# etudiants ne jouent (pour un baseline propre).
#
#   sudo ./migrer-tout.sh
#
# Equivaut a lancer a la main, dans l'ordre :
#   01-ssh-root-login.sh  02-ref-compte-cache.sh
#   03-journal-commandes-root.sh  04-snapshot-paquets.sh  05-gtfobins-env.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "A lancer en root."; exit 1; }
cd "$(dirname "$0")"

for f in 01-ssh-root-login.sh 02-ref-compte-cache.sh 03-journal-commandes-root.sh 04-snapshot-paquets.sh 05-gtfobins-env.sh; do
    echo "=== $f ==="
    bash "./$f"
    echo
done

echo "Migration complete : machine alignee sur la baseline d'aujourd'hui."
