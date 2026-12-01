# Provisioning du lab — Opération Dossier Classé

Génère l'état « jour 0 » du TP : deux VM équipes **volontairement vulnérables**
(à durcir) et un poste admin outillé. Toutes sur `10.10.10.0/24`.

## 1. Les flags (sur le poste arbitre)

```bash
./genere-flags.sh A B
# Equipe A : FLAG{A-1a2b3c4d}
# Equipe B : FLAG{B-9f8e7d6c}
```
Noter les deux jetons : ce sont les références pour valider une capture.

## 2. Les VM équipes

Debian 12 fraîche, puis sur chaque VM :

```bash
sudo ./provision-equipe.sh "Equipe A" "FLAG{A-1a2b3c4d}"
```

L'état de départ est **volontairement à durcir** : `root`/`root`,
`PermitRootLogin yes`, partage Samba `guest ok = yes`, SMB `NT1`, dossier en
`644`. C'est la matière de la phase 1, et ça garantit une surface d'attaque dès
le début.

Le script plante aussi un **compte caché** (`svc` / `Svc2024!`) avec un accès
root via `sudo` NOPASSWD sur `find` (GTFOBins) — une backdoor que les équipes
doivent **découvrir et neutraliser**.

> Prendre un **snapshot** juste après provisioning : c'est le point de reset
> entre deux manches.

## 3. Le poste admin

```bash
sudo ./provision-admin.sh      # nmap, smbclient, hydra, sshpass, tcpdump, arp-scan
```
Puis y copier le dossier `superviseur/` et lancer `superviseur.py` (dashboard de
statut). Les attaques se lancent à la main depuis ce poste — voir `CHEATSHEET.md`.

## 4. Reset d'une machine équipe

Entre deux manches ou après compromission, on remet l'état « jour 0 » avec
`reset-equipe.sh` (en root, en local). Si l'accès root a été cassé, on le
récupère par **recovery GRUB**. Procédure complète (y compris la ré-image
Clonezilla pour un reset blindé) : **`RESET.md`**.

## Fichiers

| Fichier | Rôle |
|---|---|
| `genere-flags.sh` | jetons uniques par équipe (côté arbitre) |
| `provision-equipe.sh` | baseline vulnérable d'une machine équipe |
| `provision-admin.sh` | outils du poste admin |
| `reset-equipe.sh` | remet une machine équipe à l'état « jour 0 » |
| `RESET.md` | procédure de reset (local, recovery GRUB, ré-image) |
