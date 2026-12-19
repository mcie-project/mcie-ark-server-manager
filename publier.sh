#!/usr/bin/env bash
# ============================================================================
#  Publication sur GitHub + création de la release ISO (MCIE ARK Server Manager)
#
#  ./publier.sh            envoie le dépôt et crée le tag de version :
#                          GitHub construit alors l'ISO et publie la release.
#  ./publier.sh --force    remplace le contenu actuel du dépôt GitHub par celui-ci
#                          (si le dépôt a été rempli autrement, par ex. par téléversement web)
# ============================================================================
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
REPO="https://github.com/mcie-project/mcie-ark-server-manager.git"
VERSION="$(sed -n 's/^VERSION="\(.*\)"/\1/p' install.sh)"
TAG="v$VERSION"
FORCE=0; [[ "${1:-}" == "--force" ]] && FORCE=1

command -v git >/dev/null || { echo "Installez git : sudo apt install git"; exit 1; }
[[ -d .git ]] || { echo "Ce dossier n'est pas un dépôt git."; exit 1; }
git remote get-url origin >/dev/null 2>&1 || git remote add origin "$REPO"
git branch -M main

echo "==> Envoi de la branche main vers $REPO"
if [[ $FORCE -eq 1 ]]; then
  read -rp "Le contenu actuel du dépôt GitHub sera remplacé. Continuer ? [o/N] " r
  [[ "$r" =~ ^[oOyY]$ ]] || exit 1
  git push --force -u origin main
elif ! git push -u origin main; then
  echo
  echo "Le dépôt GitHub contient un historique différent (fichiers déposés autrement)."
  echo "Pour le remplacer par cette version : ./publier.sh --force"
  exit 1
fi

echo "==> Release $TAG"
if git ls-remote --exit-code --tags origin "refs/tags/$TAG" >/dev/null 2>&1; then
  echo "Le tag $TAG existe déjà sur GitHub : augmentez VERSION dans install.sh pour une nouvelle release."
  exit 0
fi
git tag -f -a "$TAG" -m "MCIE ARK Server Manager $VERSION"
git push origin "$TAG"
cat <<MSG

C'est parti ! GitHub construit l'ISO (15 à 25 minutes) :
  suivi    : https://github.com/mcie-project/mcie-ark-server-manager/actions
  release  : https://github.com/mcie-project/mcie-ark-server-manager/releases/tag/$TAG
MSG
