# Migration des machines — hier → aujourd'hui

Fait évoluer une machine équipe **déployée avec la version d'hier (30/11)** vers
la baseline d'**aujourd'hui (01/12)**, **sans reprovisionner**.

À lancer **en root, en local** sur chacune des 3 machines, de préférence
**avant** que les étudiants ne jouent (pour un baseline propre).

## Un script par feature

Chaque feature ajoutée depuis hier a son propre script, indépendant et
idempotent (ré-exécutable sans casse). Ordre conseillé :

| Script | Feature | Change sur la machine |
|---|---|---|
| `01-ssh-root-login.sh` | Connexion SSH root robuste | drop-in `/etc/ssh/sshd_config.d/00-lab.conf` (`PermitRootLogin yes` + `PasswordAuthentication yes`) + restart |
| `02-ref-compte-cache.sh` | Référence du compte caché | `/var/lib/.sysmaint` (nom anodin, **base64**) ; sudoers `90-svc` → `90-cache` ; purge de l'ancien `/opt/.compte-cache` |
| `03-journal-commandes-root.sh` | Journal des commandes root | `/etc/profile.d/09-histlog.sh` + `/var/log/.cmdlog` (640 `root:<compte>`) |
| `04-snapshot-paquets.sh` | Snapshot paquets baseline | `/opt/.baseline-pkgs` (purge au `reset-equipe.sh`) |
| `05-gtfobins-env.sh` | Vecteur GTFOBins `find` → `env` | sudoers du compte caché réécrit en `NOPASSWD: /usr/bin/env` (exploit `sudo env /bin/sh`) |

## Tout appliquer d'un coup

```bash
sudo ./migrer-tout.sh      # lance 01 -> 04 dans l'ordre
```

Ou feature par feature, dans l'ordre du tableau :

```bash
sudo ./01-ssh-root-login.sh
sudo ./02-ref-compte-cache.sh
sudo ./03-journal-commandes-root.sh
sudo ./04-snapshot-paquets.sh
sudo ./05-gtfobins-env.sh
```

## À savoir

- **`02` — compte caché personnalisé ?** Si tu avais changé nom/home/pass hier,
  édite les 3 variables en tête de `02-ref-compte-cache.sh` avant de lancer.
  `03` relit ensuite le nom depuis `/var/lib/.sysmaint`.
- **`01` peut-être déjà fait.** Si tu as appliqué le dépannage SSH à la main sur
  une machine, `01` est sans effet (il réécrit le même drop-in).
- **`03` — journal actif** à la **prochaine session bash de root** (nouveau login),
  pas pour le shell courant.
- **`05` après `02`.** `05` écrit dans `90-cache` si la feature `02` est déjà
  passée, sinon dans `90-svc` (il gère les deux). L'orchestrateur respecte l'ordre.
  L'état d'hier (`old-operation-dossier-classe/`) reste volontairement sur `find` :
  c'est `05` qui fait évoluer tes machines vers `env`.
- **`04` — limite connue.** `/opt/.preprov-pkgs` (état des paquets **avant**
  provisioning) ne peut pas être reconstruit rétroactivement. Sur ces 3 machines,
  `hard-reset-equipe.sh` retombera donc sur sa **liste de secours** au lieu d'une
  purge exacte. Pour les futures images, c'est `provision-equipe.sh` qui le capture
  au bon moment.

## Côté poste admin (nouveaux outils du kit, rien à migrer sur les VM)

- **`audit-equipe.sh`** : état des protections d'une machine (SSH, ufw, fail2ban…).
- **`hard-reset-equipe.sh`** : retour à l'état d'avant provisioning (déprovisionnement).

Ils sont dans le kit à jour (`operation-dossier-classe/provisioning/`) ; il suffit
de les copier sur le poste admin.
