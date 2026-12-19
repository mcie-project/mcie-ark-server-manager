<p align="center"><img src="artwork/wallpaper-1920x1080.png" alt="MCIE ARK Server Manager" width="100%"></p>

# MCIE ARK Server Manager

**ISO Debian 13 + panneau web** pour héberger et configurer facilement un serveur dédié **ARK: Survival Evolved**.

- 💿 **ISO Debian 13 prête à l'emploi** : installation en français, menus de démarrage personnalisés (BIOS et UEFI), écrans qui calculent la **RAM nécessaire selon le nombre de joueurs et la carte**.
- 🧙 **Assistant du premier démarrage** : vérification de la RAM, swap si besoin, SteamCMD, téléchargement d'ARK, mot de passe du panneau.
- 🖥️ **Panneau web complet** : plus de 100 réglages en français avec recherche, préréglages ×1 à ×10, mods, cluster, ligne de lancement, éditeur INI avec copies de sécurité, console RCON, journaux, mise à jour d'ARK en un clic, calculateur de RAM.
- 🪶 **Léger** : Python 3 seul, sans aucune dépendance.

## Configuration requise

| | Minimum | Conseillé |
|---|---|---|
| Processeur | 64 bits, 2 cœurs | 4 cœurs rapides |
| Disque | 40 Go | 60 Go SSD |
| RAM | carte + 100 Mo/joueur + 1 Go | (carte + 150 Mo/joueur + 1 Go) × 1,25 |

**Exemple : 30 joueurs sur The Island → 8,5 Go minimum pour lancer le jeu, 16 Go conseillés.** Le tableau complet est dans le [guide](docs/GUIDE.md#2-configuration-requise).

**Plateformes :** PC Steam et PC Epic Games (cross-play). Xbox, PlayStation et Switch ne peuvent pas rejoindre un serveur ARK: Survival Evolved hébergé sous Linux ([détails](docs/GUIDE.md#3-plateformes-et-cross-play)).

## Démarrage rapide

**Avec l'ISO :** téléchargez l'ISO dans [Releases](../../releases), copiez-la sur une clé USB (Rufus ou `dd`), démarrez dessus et suivez les écrans.

**Sur une Debian 13 existante :**
```bash
git clone https://github.com/mcie-project/mcie-ark-server-manager.git
cd mcie-ark-server-manager
sudo ./install.sh --with-ark --players 30 --map TheIsland --start
```
Le panneau est ensuite accessible sur `http://<ip-du-serveur>:8090` (utilisateur `admin`).

**Construire l'ISO :** `sudo apt install xorriso cpio gzip curl && ./iso/build-iso.sh`. Sinon, `./publier.sh` laisse GitHub la construire et la publier dans *Releases* (voir [PUBLIER.md](PUBLIER.md)).

## Contenu du dépôt

```
install.sh                 installation / mise à jour sur Debian 13
panel/                     panneau web (app.py + index.html + images)
iso/build-iso.sh           construction de l'ISO à partir de la netinst Debian 13 officielle
iso/preseed.cfg            préconfiguration de l'installeur
iso/d-i/                   écrans « besoins matériels / joueurs / carte » de l'installeur
iso/mcie-firstboot.*       assistant du premier démarrage
artwork/                   fond d'écran, menus de démarrage, bandeau (illustration originale)
scripts/make-artwork.py    génération de l'illustration
docs/GUIDE.md              guide complet
publier.bat, publier.ps1     publication sous Windows (double-clic)
publier.sh, PUBLIER.md     publication sous Linux, mode d'emploi
.github/workflows/         construction automatique de l'ISO et publication dans Releases
```

## Licence

MIT. ARK: Survival Evolved est une marque de Studio Wildcard. Ce projet n'est ni affilié à Studio Wildcard ni approuvé par eux. Le jeu est téléchargé depuis Steam (application 376030) sur votre machine. L'illustration est une création originale : elle ne reprend aucune image du jeu.
