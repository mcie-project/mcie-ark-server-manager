# Publier le dépôt et la release ISO

L'ISO (environ 800 Mo) n'est pas stockée dans le dépôt : chaque fichier du dépôt fait moins de 25 Mo. **GitHub construit l'ISO lui-même** et la publie dans *Releases*, avec tout le nécessaire :

| Fichier de la release | Rôle |
|---|---|
| `mcie-ark-server-manager-<version>-debian13-amd64.iso` + `.sha256` | ISO Debian 13 avec la solution intégrée |
| `mcie-ark-server-manager-<version>.tar.gz` + `.sha256` | La solution seule, pour une Debian 13 existante |
| `GUIDE-MCIE-ARK.md` | Guide complet |

## En une commande (Linux, ou Git Bash sous Windows)

```bash
./publier.sh
```

Le script envoie la branche `main` vers `https://github.com/mcie-project/mcie-ark-server-manager` puis crée le tag `v<version>`. Ce tag déclenche le workflow **« ISO et release »**. Suivez-le dans l'onglet *Actions* : comptez 15 à 25 minutes, après quoi la release apparaît dans *Releases*.

Si le dépôt GitHub contient déjà des fichiers déposés autrement (par exemple téléversés depuis le site), lancez `./publier.sh --force` pour les remplacer par cette version.

## Nouvelle version

1. Changez `VERSION="…"` dans `install.sh`.
2. Faites un commit : `git commit -am "Version x.y.z"`.
3. Lancez `./publier.sh`.

## Sans le script

Dans l'onglet *Actions*, choisissez « ISO et release » puis *Run workflow* : l'ISO est fournie en artefact (téléchargeable 7 jours). Vous pouvez aussi créer une release depuis l'interface GitHub avec un tag `v1.0.0` : le workflow se déclenche de la même façon.
