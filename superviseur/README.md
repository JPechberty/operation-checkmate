# Dashboard de statut — superviseur

Tableau de bord **live** du lab : une carte par équipe avec l'état des services
(**SSH** et **Samba**) et la **disponibilité**. Python 3 stdlib, aucune
dépendance, rien sur disque.

## Lancer

```bash
python3 superviseur.py          # sonde réelle du lab
python3 superviseur.py --demo   # données factices, aucun accès réseau
```
Puis ouvrir `http://<ip-admin>:8080/`.

**Visualiser sans lab** : ouvrir `dashboard.html` directement dans un navigateur
(bascule auto en données simulées), ou utiliser le bouton **« Mode démo »**.

## Ce qu'il fait

- Sonde douce toutes les 15 s : connexion TCP sur `22` (SSH) et `445` (Samba).
  Simple `connect`, donc **ne déclenche pas `fail2ban`**.
- Par équipe : badges **SSH** / **Samba** (✓ / ✕) et **disponibilité** (% de
  relevés où les deux répondent).
- API : `GET /api/state`.

## Configurer

`config.json` : IP admin, liste des équipes, intervalle de sonde, port web.
Pour 3+ équipes, allonger `equipes`.

## Attaques

Le dashboard **ne lance pas** d'attaques : elles se font à la main depuis le
terminal SSH du poste admin. Voir **`CHEATSHEET.md`** à la racine du kit.
