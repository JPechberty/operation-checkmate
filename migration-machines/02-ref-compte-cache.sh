#!/usr/bin/env bash
# Feature 02 — Reference du compte cache : nom de fichier anodin + contenu base64,
# et drop-in sudoers generique.
#
# Hier : rien cote reference ; le sudoers du compte cache s'appelait 90-svc.
# Aujourd'hui : nom/home/pass du compte cache enregistres dans /var/lib/.sysmaint
# (encode base64 — PAS du chiffrement, juste pour qu'un `cat` au hasard ne revele
# rien), relus par reset-equipe.sh et audit-equipe.sh ; sudoers renomme 90-cache.
#
# ADAPTER les 3 variables si tu avais personnalise le compte cache hier.
#
#   sudo ./02-ref-compte-cache.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "A lancer en root."; exit 1; }

CACHE_USER=svc
CACHE_HOME=/home/svc
CACHE_PASS='Svc2024!'

printf 'CACHE_USER=%s\nCACHE_HOME=%s\nCACHE_PASS=%s\n' \
    "$CACHE_USER" "$CACHE_HOME" "$CACHE_PASS" | base64 > /var/lib/.sysmaint
chmod 600 /var/lib/.sysmaint
rm -f /opt/.compte-cache   # purge d'une ancienne reference en clair si deja migree

if [ -f /etc/sudoers.d/90-svc ] && [ ! -f /etc/sudoers.d/90-cache ]; then
    mv /etc/sudoers.d/90-svc /etc/sudoers.d/90-cache
fi

echo "[02] Reference compte cache -> /var/lib/.sysmaint (base64) ; sudoers -> 90-cache."
