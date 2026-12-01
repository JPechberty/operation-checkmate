# ♟️ Operation Checkmate

> TP **CTF attaque / défense** pour BTS SIO (orientation SISR).
> Deux équipes, deux serveurs Debian à durcir, un seul objectif : mettre
> l'adversaire **échec et mat** en lui volant son dossier confidentiel — sans
> laisser tomber ses propres défenses.

L'image des échecs résume la partie : ton **roi**, c'est le fichier confidentiel
à protéger ; tes **pièces**, les services SSH et Samba qu'il faut garder debout
pour marquer ; l'adversaire, lui, cherche la **brèche** qui fait tomber la
position. On attaque et on défend **en même temps**.

---

## 🎯 Le scénario

Chaque équipe reçoit une VM Debian 12 **volontairement vulnérable** (root/root,
SSH ouvert, partage Samba en invité, un compte caché planqué). Deux phases qui se
chevauchent :

1. **Durcir** sa propre machine (mots de passe, SSH, Samba, compte caché à
   neutraliser) sans couper ses services — un service injoignable = plus de points.
2. **Percer** la machine adverse pour lire son `secret.txt` et soumettre le jeton
   exact à l'arbitre.

L'arbitre suit l'état des services en temps réel sur un dashboard et lance les
attaques à la main depuis un poste admin (idéalement sous Kali).

> ⚠️ **Réseau fermé, usage pédagogique.** Tout se joue sur un réseau physique
> isolé, sans accès Internet. Hors de ce cadre, un accès non autorisé est un
> délit (art. 323-1 du Code pénal). Ce kit n'a aucune autre finalité que
> l'enseignement encadré.

---

## 📦 Structure du repo

```
.
├── README.md                 ← ce fichier
├── CHEATSHEET.md             ← attaques manuelles, pas à pas (poste admin)
├── grille-score.xlsx         ← décompte par équipe, totaux automatiques
├── provisioning/             ← mise en place du lab
│   ├── PROVISIONING.md        · guide de déploiement
│   ├── RESET.md               · remise à zéro entre deux manches
│   ├── genere-flags.sh        · jetons uniques par équipe
│   ├── provision-equipe.sh    · baseline vulnérable d'une VM équipe
│   ├── provision-admin.sh     · outils du poste admin
│   ├── reset-equipe.sh        · retour à l'état « jour 0 »
│   ├── hard-reset-equipe.sh   · retour à l'état d'avant provisioning
│   └── audit-equipe.sh        · état des protections d'une machine
└── superviseur/              ← dashboard live du statut des services
    ├── superviseur.py         · sonde SSH/Samba + serveur web
    ├── dashboard.html         · affichage par équipe
    └── config.json            · équipes et cibles
```

---

## 🚀 Mise en place (de zéro)

1. **Poste arbitre** — `sudo provisioning/provision-admin.sh` (outils d'attaque),
   puis copier `superviseur/` dessus et lancer `python3 superviseur/superviseur.py`.
2. **Flags** — `provisioning/genere-flags.sh A B` → noter les deux jetons.
3. **VM équipes** — Debian 12 fraîche sur `10.10.10.0/24`, puis sur chacune :
   ```bash
   sudo ./provision-equipe.sh "Equipe A" "FLAG{A-xxxxxxxx}"
   ```
   Prendre un **snapshot** juste après : c'est le point de reset entre manches.
4. **Pendant le TP** — suivre les services sur `http://<admin>:8080/`, lancer les
   attaques depuis le terminal admin (`CHEATSHEET.md`), scorer avec la grille.

Entre deux manches : `reset-equipe.sh` (état « jour 0 »). En cas de machine
cassée : `hard-reset-equipe.sh`, ou ré-image Clonezilla (voir `RESET.md`).

---

## 🖥️ Poste admin sous Kali

Si l'arbitre utilise **Kali**, tous les outils d'attaque sont déjà préinstallés
(les `apt install` de `provision-admin.sh` deviennent inutiles). La boîte à outils
utile — par phase — est détaillée en fin de `CHEATSHEET.md`.

## 🧪 Essai rapide (sans lab)

```bash
python3 superviseur/superviseur.py --demo
```
ou ouvrir `superviseur/dashboard.html` dans un navigateur (bascule auto en démo).

---

## 📚 Compétences visées (BTS SIO SISR)

- Durcissement de services Linux (SSH, Samba, comptes, `sudo`).
- Reconnaissance réseau et énumération de services.
- Escalade de privilèges (GTFOBins, SUID, capabilities).
- Supervision de disponibilité et réaction à incident.
- Posture défensive **et** offensive dans un cadre légal et éthique.