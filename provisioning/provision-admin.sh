#!/usr/bin/env bash
# Poste d'administration (10.10.10.1) -- dashboard de statut + outils d'attaque
# (lancees a la main, voir CHEATSHEET.md). A lancer en root sur une Debian 12.
set -euo pipefail

apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    nmap smbclient hydra sshpass tcpdump arp-scan python3

echo
echo "Poste admin pret."
echo "  Dashboard : copier le dossier 'superviseur/' ici, puis"
echo "              python3 superviseur/superviseur.py   -> http://10.10.10.1:8080/"
echo "  Attaques  : a lancer a la main depuis ce terminal, voir CHEATSHEET.md."
echo "  (enum4linux-ng et bettercap, cites dans le cheatsheet, s'installent a part si besoin.)"
