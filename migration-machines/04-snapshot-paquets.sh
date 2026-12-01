#!/usr/bin/env bash
# Feature 04 — Snapshot des paquets baseline (pour la purge au reset).
#
# /opt/.baseline-pkgs = liste des paquets installes manuellement a l'etat
# "jour 0". reset-equipe.sh s'en sert pour purger ce que les etudiants auraient
# ajoute pendant la manche.
#
#   sudo ./04-snapshot-paquets.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "A lancer en root."; exit 1; }

[ -f /opt/.baseline-pkgs ] || apt-mark showmanual | sort > /opt/.baseline-pkgs

echo "[04] Snapshot paquets -> /opt/.baseline-pkgs."
echo "     NB : /opt/.preprov-pkgs (etat AVANT provisioning) ne peut pas etre"
echo "          reconstruit retroactivement -> sur ces machines, hard-reset-equipe.sh"
echo "          utilisera sa liste de secours au lieu d'une purge exacte."
