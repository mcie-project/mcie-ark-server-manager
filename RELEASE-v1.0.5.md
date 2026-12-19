## MCIE ARK Server Manager 1.0.5 pour Debian 13

**Nouveau en 1.0.5** : le nom du serveur et le nombre de joueurs choisis dans le panneau sont toujours appliqués : ils sont passés sur la ligne de commande et réappliqués avant chaque démarrage, car ARK réécrit ses fichiers en s'arrêtant ; l'adresse d'écoute est fixée pour que le serveur n'apparaisse plus en double dans la liste LAN ; nouvelle section de dépannage « délai dépassé » (redirections Freebox + TP-Link, NAT loopback). Les versions précédentes restent disponibles dans les Releases.

Serveur dédié **ARK: Survival Evolved** sous Debian 13 : ISO d'installation avec la solution intégrée, applications et documentation.

| Fichier | Contenu |
|---|---|
| 💿 `mcie-ark-server-manager-1.0.5-debian13-amd64.iso` | **ISO d'installation** : Debian 13 + la solution (calcul de la RAM dans l'installeur, assistant du premier démarrage, panneau web) |
| `mcie-ark-server-manager-1.0.5-debian13-amd64.iso.sha256` | somme de contrôle de l'ISO |
| 📦 `mcie-ark-server-manager-1.0.5-debian13.zip` | l'application pour une Debian 13 existante : `sudo sh install.sh` |
| 📘 `mcie-ark-server-manager-1.0.5-debian13-documentation-pdf-html.zip` | le guide en Markdown, HTML et PDF |
| 🧰 `mcie-ark-server-manager-iso-kit-1.0.5-debian13.zip` | le kit pour construire l'ISO soi-même |
| `SHA256SUMS` | sommes de contrôle des zips |

**Installation :** copiez l'ISO sur une clé USB (Rufus en mode DD ou `dd`), démarrez dessus et suivez les écrans. Panneau web : `http://IP:9090` (utilisateur `admin`).

**RAM :** 30 joueurs sur The Island : **8,5 Go minimum** pour lancer le jeu, **16 Go conseillés**.
**Plateformes :** PC Steam et PC Epic Games (cross-play). Xbox, PlayStation et Switch ne peuvent pas rejoindre un serveur ARK: Survival Evolved sous Linux.

**Nouveau en 1.0.5 :** construction de l'ISO corrigée (méthode officielle Debian, avec deux méthodes de secours) ; dépôt organisé comme MCIE Mail et MCIE Server.
