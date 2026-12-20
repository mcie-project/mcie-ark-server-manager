# MCIE ARK Server Manager 1.0.7 pour Debian 13

Mise à jour corrective : **« délai dépassé » à la connexion des joueurs**, en local comme depuis Internet.

## Nouveautés

- Correction du « délai dépassé » à la connexion : avant chaque démarrage (--prepare-start), le serveur attend que la machine ait son adresse IP, sa passerelle et un DNS qui répond (jusqu'à 2 minutes). Au démarrage de la machine, ARK pouvait démarrer avant le réseau : adresse d'écoute (MultiHome) absente ou fausse et connexion à Steam échouée.
- steamclient.so vérifié et réparé avant chaque démarrage (~/.steam/sdk64 et ~/.steam/sdk32). Sans ce fichier, « SteamAPI_Init() failed » : le serveur tourne mais refuse les joueurs.
- Tableau de bord : nouvelle zone « Connexion des joueurs » (adresse locale, ports 7777, 7778 et 27015/UDP réellement à l'écoute, erreurs Steam / port occupé relevées dans le journal). En console : `sudo mcie-diagnostic-ark`.
- Installation : la carte réseau à adresse fixe passe de « allow-hotplug » à « auto » (le démarrage attend le réseau) ; si un pare-feu ufw ou firewalld est actif, les ports du jeu sont ouverts ; service du jeu : délai de démarrage porté à 5 minutes.
- Assistant du premier démarrage : la configuration réseau saisie utilise « auto ».

## Mettre à jour une installation existante

Sur le serveur, depuis le dossier de la nouvelle version :

```
sudo sh install.sh
```

La configuration, les mots de passe et les sauvegardes sont conservés. Redémarrez ensuite la machine (ou les serveurs de jeu), puis regardez la zone « Connexion des joueurs » du tableau de bord.
