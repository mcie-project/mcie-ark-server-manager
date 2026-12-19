## MCIE ARK Server Manager — ISO Debian 13 avec la solution intégrée

| Fichier | Contenu |
|---|---|
| `mcie-ark-server-manager-<version>-debian13-amd64.iso` | **ISO d'installation** : Debian 13, écrans de calcul RAM / joueurs / carte, assistant du premier démarrage, panneau web intégré. |
| `….iso.sha256` | Somme de contrôle de l'ISO. |
| `mcie-ark-server-manager-<version>.tar.gz` | La solution seule, pour l'installer sur une Debian 13 existante (`sudo ./install.sh --with-ark`). |
| `GUIDE-MCIE-ARK.md` | Guide complet (configuration requise, RAM par joueur, plateformes, ports, dépannage). |

### Installation
1. Vérifiez l'ISO : `sha256sum -c mcie-ark-server-manager-*.iso.sha256`.
2. Copiez-la sur une clé USB avec Rufus (mode DD) ou `dd`.
3. Démarrez sur la clé et suivez les écrans. Panneau web : `http://<ip>:8090`.

**RAM :** 30 joueurs sur The Island demandent 8,5 Go minimum et 16 Go conseillés. L'installeur calcule les besoins de votre configuration.
**Plateformes :** PC Steam et PC Epic Games.
