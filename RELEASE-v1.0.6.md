## MCIE ARK Server Manager 1.0.6 pour Debian 13

**Nouveau en 1.0.6** : installation de l'ISO avec configuration réseau manuelle obligatoire (adresse IP fixe, masque, passerelle, DNS ; plus de DHCP), et vérification ou modification du réseau par l'assistant du premier démarrage. Les versions précédentes restent disponibles dans les Releases.

Serveur dédié **ARK: Survival Evolved** sous Debian 13 : ISO d'installation avec la solution intégrée, applications et documentation.

| Fichier | Contenu |
|---|---|
| 💿 `mcie-ark-server-manager-1.0.6-debian13-amd64.iso` | **ISO d'installation** : Debian 13 + la solution (calcul de la RAM dans l'installeur, assistant du premier démarrage, panneau web) |
| `mcie-ark-server-manager-1.0.6-debian13-amd64.iso.sha256` | somme de contrôle de l'ISO |
| 📦 `mcie-ark-server-manager-1.0.6-debian13.zip` | l'application pour une Debian 13 existante : `sudo sh install.sh` |
| 📘 `mcie-ark-server-manager-1.0.6-debian13-documentation-pdf-html.zip` | le guide en Markdown, HTML et PDF |
| 🧰 `mcie-ark-server-manager-iso-kit-1.0.6-debian13.zip` | le kit pour construire l'ISO soi-même |
| `SHA256SUMS` | sommes de contrôle des zips |

**Installation :** copiez l'ISO sur une clé USB (Rufus en mode DD ou `dd`), démarrez dessus et suivez les écrans. Panneau web : `http://IP:9090` (utilisateur `admin`).

**RAM :** 30 joueurs sur The Island : **8,5 Go minimum** pour lancer le jeu, **16 Go conseillés**.
**Plateformes :** PC Steam et PC Epic Games (cross-play). Xbox, PlayStation et Switch ne peuvent pas rejoindre un serveur ARK: Survival Evolved sous Linux.

**Nouveau en 1.0.6 :** construction de l'ISO corrigée (méthode officielle Debian, avec deux méthodes de secours) ; dépôt organisé comme MCIE Mail et MCIE Server.
