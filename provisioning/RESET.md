# Reset d'une machine équipe

Sur des machines **physiques** (pas de snapshot VM), on remet l'état « jour 0 »
avec `reset-equipe.sh`. Selon l'état de la machine, trois cas.

## 1. Cas normal — l'accès root fonctionne encore

En local sur la machine (ou via le compte caché si toujours valide), en root :

```bash
sudo ./reset-equipe.sh "FLAG{A-nouveau-jeton}"   # nouvelle manche, nouveau flag
sudo ./reset-equipe.sh                            # garde le flag existant
```

## 2. Accès root perdu — recovery via GRUB

Si une équipe a changé le mot de passe root et/ou cassé SSH, on récupère un
shell root **sans mot de passe** par GRUB, on réinitialise le mot de passe, puis
on relance le script sous un système normal.

1. Démarrer la machine. Afficher le menu **GRUB** : maintenir **Shift** (BIOS)
   ou appuyer plusieurs fois sur **Échap** (UEFI) juste après le POST.
2. Surligner l'entrée Debian (**ne pas valider**), appuyer sur **`e`**.
3. Repérer la ligne qui commence par `linux … vmlinuz …`, aller en fin de ligne.
   Remplacer `ro quiet` par `rw` et ajouter `init=/bin/bash` → la ligne finit
   par `… rw init=/bin/bash`.
4. **Ctrl+X** (ou F10) pour démarrer → invite `#` (root, sans mot de passe).
5. Si `/` est en lecture seule : `mount -o remount,rw /`.
6. Réinitialiser le mot de passe root :
   ```bash
   echo 'root:root' | chpasswd
   ```
7. Repasser en démarrage normal : `exec /sbin/init`  (ou `sync; reboot -f`).
8. Se reconnecter en **root / root**, puis lancer le reset complet :
   ```bash
   sudo ./reset-equipe.sh "FLAG{…}"
   ```

> **Pourquoi en deux temps ?** Sous `init=/bin/bash`, **systemd ne tourne pas** :
> les `systemctl` (redémarrage/activation des services) sont inopérants. On s'en
> sert donc uniquement pour **récupérer root**, puis le vrai reset se fait sous
> un système démarré normalement.

*Alternative* : menu `Advanced options → … (recovery mode) → root — Drop to root
shell`. Plus simple, mais il **demande le mot de passe root** → inutilisable si
l'équipe l'a changé. D'où la méthode `init=/bin/bash`.

*Option* : pour empêcher les étudiants d'utiliser GRUB eux-mêmes, protéger GRUB
par mot de passe (`grub-mkpasswd-pbkdf2` + `set superusers`) — mais le prof doit
alors le connaître.

## 3. Reset blindé — ré-imager le disque

Un reset logiciel n'efface pas une persistance exotique posée par un attaquant
root (binaire modifié, unit systemd, module noyau…). Pour une remise à zéro
**garantie**, ré-imager le disque depuis l'image master avec **Clonezilla**
(ou FOG, ou `dd`). C'est l'équivalent physique du snapshot — plus lent, mais
sûr. À prévoir entre deux sessions, ou si une machine est vraiment compromise.
