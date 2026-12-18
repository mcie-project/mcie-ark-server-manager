#!/usr/bin/env bash
# ============================================================================
#  MCIE ARK Server Manager — construction de l'ISO Debian 13
#
#  ./iso/build-iso.sh                         # télécharge la netinst Debian 13 officielle
#  ./iso/build-iso.sh debian-13.x-amd64-netinst.iso   # ou utilise une ISO locale
#
#  Dépendances (Debian/Ubuntu) : sudo apt install xorriso cpio gzip curl
#  Résultat : dist/mcie-ark-server-manager-<version>-debian13-amd64.iso
# ============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(sed -n 's/^VERSION="\(.*\)"/\1/p' "$ROOT/install.sh")"
OUT="${OUT:-$ROOT/dist}"
CACHE="${CACHE:-$ROOT/.cache}"
MIRROR="${MIRROR:-https://cdimage.debian.org/debian-cd/current/amd64/iso-cd}"
NAME="mcie-ark-server-manager-${VERSION}-debian13-amd64"
VOLID="MCIE_ARK_13"

for b in xorriso cpio gzip curl sha256sum md5sum; do
  command -v "$b" >/dev/null || { echo "Commande manquante : $b (sudo apt install xorriso cpio gzip curl)"; exit 1; }
done
mkdir -p "$OUT" "$CACHE"

# ---------------------------------------------------------------- ISO Debian de base
SRC_ISO="${1:-}"
if [[ -z "$SRC_ISO" ]]; then
  echo "==> Recherche de la dernière netinst Debian 13 sur $MIRROR"
  curl -fsSL "$MIRROR/SHA256SUMS" -o "$CACHE/SHA256SUMS"
  ISO_FILE=$(awk '/debian-13\.[0-9.]+-amd64-netinst\.iso$/{print $2}' "$CACHE/SHA256SUMS" | tail -1)
  [[ -n "$ISO_FILE" ]] || { echo "Aucune netinst Debian 13 trouvée sur le miroir."; exit 1; }
  SRC_ISO="$CACHE/$ISO_FILE"
  if [[ ! -f "$SRC_ISO" ]] || ! (cd "$CACHE" && grep " $ISO_FILE\$" SHA256SUMS | sha256sum -c --quiet -); then
    echo "==> Téléchargement de $ISO_FILE"
    curl -fL --retry 3 "$MIRROR/$ISO_FILE" -o "$SRC_ISO"
    (cd "$CACHE" && grep " $ISO_FILE\$" SHA256SUMS | sha256sum -c -)
  fi
fi
[[ -f "$SRC_ISO" ]] || { echo "ISO introuvable : $SRC_ISO"; exit 1; }
echo "==> ISO de base : $SRC_ISO"

WORK=$(mktemp -d)
trap 'chmod -R u+w "$WORK" 2>/dev/null; rm -rf "$WORK"' EXIT
ISO="$WORK/iso"

echo "==> Extraction"
xorriso -osirrox on -indev "$SRC_ISO" -extract / "$ISO" >/dev/null 2>&1
chmod -R u+w "$ISO"

# ---------------------------------------------------------------- contenu MCIE
echo "==> Ajout de MCIE ARK Server Manager $VERSION"
P="$ISO/mcie"
mkdir -p "$P/iso"
cp -a "$ROOT/install.sh" "$ROOT/panel" "$ROOT/docs" "$ROOT/artwork" "$P/"
cp -a "$ROOT/README.md" "$ROOT/LICENSE" "$P/" 2>/dev/null || true
cp "$ROOT/iso/mcie-firstboot.sh" "$ROOT/iso/mcie-firstboot.service" "$P/iso/"
rm -rf "$P/panel/__pycache__"
cp "$ROOT/docs/GUIDE.md" "$ISO/GUIDE-MCIE-ARK.md"

# ---------------------------------------------------------------- préconfiguration dans les initrd
echo "==> Préconfiguration de l'installeur"
ADD="$WORK/initrd-add"
mkdir -p "$ADD/mcie-di"
cp "$ROOT/iso/preseed.cfg" "$ADD/preseed.cfg"
cp "$ROOT/iso/d-i/mcie-ask.sh" "$ROOT/iso/d-i/mcie.templates" "$ADD/mcie-di/"
chmod 755 "$ADD/mcie-di/mcie-ask.sh"
n=0
while IFS= read -r -d '' rd; do
  (cd "$ADD" && find . | cpio -H newc -o --quiet | gzip -9) >> "$rd"
  n=$((n+1))
done < <(find "$ISO/install.amd" -name 'initrd.gz' -print0)
[[ $n -gt 0 ]] || { echo "Aucun initrd trouvé dans install.amd/"; exit 1; }
echo "    $n initrd modifié(s)"

# ---------------------------------------------------------------- habillage des menus de démarrage
echo "==> Habillage (menus BIOS et UEFI)"
while IFS= read -r -d '' s; do
  cp "$ROOT/artwork/splash-640x480.png" "$s"
done < <(find "$ISO" -name 'splash.png' -print0)

# Menu BIOS (isolinux)
if [[ -d "$ISO/isolinux" ]]; then
  sed -i 's/^menu title .*/menu title MCIE ARK Server Manager - Debian 13/' "$ISO"/isolinux/*.cfg || true
  sed -i -E 's/menu label \^Graphical install$/menu label ^Installer MCIE ARK Server Manager (graphique)/;
             s/menu label \^Install$/menu label ^Installer MCIE ARK Server Manager (texte)/' "$ISO"/isolinux/*.cfg || true
  # stdmenu : couleurs du thème
  if [[ -f "$ISO/isolinux/stdmenu.cfg" ]]; then
    sed -i -E 's/^menu color sel .*/menu color sel * #ff1b0d05 #fff39c3d none/;
               s/^menu color title .*/menu color title * #ffffbf6b #00000000 none/' "$ISO/isolinux/stdmenu.cfg"
  fi
fi

# Menu UEFI (GRUB)
if [[ -f "$ISO/boot/grub/grub.cfg" ]]; then
  sed -i -E "s/menuentry --hotkey=g 'Graphical install'/menuentry --hotkey=g 'Installer MCIE ARK Server Manager (graphique)'/;
             s/menuentry --hotkey=i 'Install'/menuentry --hotkey=i 'Installer MCIE ARK Server Manager (texte)'/" "$ISO/boot/grub/grub.cfg"
  for th in "$ISO"/boot/grub/theme/*; do
    [[ -f "$th" ]] && sed -i -E 's/^title-text: .*/title-text: "MCIE ARK Server Manager - Debian 13"/' "$th"
  done
fi
[[ -f "$ISO/.disk/info" ]] && echo -n "MCIE ARK Server Manager $VERSION ($(cat "$ISO/.disk/info"))" > "$ISO/.disk/info.new" && mv "$ISO/.disk/info.new" "$ISO/.disk/info"

# ---------------------------------------------------------------- sommes de contrôle et ISO finale
echo "==> Sommes de contrôle"
if [[ -f "$ISO/md5sum.txt" ]]; then
  (cd "$ISO" && find . -type f ! -name md5sum.txt ! -path './isolinux/*' ! -path './boot/*' -print0 | sort -z | xargs -0 md5sum > md5sum.txt)
fi

echo "==> Construction de $NAME.iso"
rm -f "$OUT/$NAME.iso"
if [[ "${MCIE_TEST_NOBOOT:-0}" == "1" ]]; then
  xorriso -as mkisofs -quiet -r -J -V "$VOLID" -o "$OUT/$NAME.iso" "$ISO"
else
  # « replay » reprend à l'identique le démarrage BIOS (isolinux) et UEFI (GRUB) de l'ISO Debian,
  # ainsi que le mode hybride (clé USB).
  xorriso -indev "$SRC_ISO" -outdev "$OUT/$NAME.iso" \
    -volid "$VOLID" \
    -map "$ISO" / \
    -boot_image any replay 2>&1 | grep -vE '^(xorriso : UPDATE|Drive current)' || true
fi
[[ -s "$OUT/$NAME.iso" ]] || { echo "Échec de la création de l'ISO"; exit 1; }
(cd "$OUT" && sha256sum "$NAME.iso" > "$NAME.iso.sha256")
echo
echo "ISO prête : $OUT/$NAME.iso ($(du -h "$OUT/$NAME.iso" | cut -f1))"
echo "SHA256    : $(cut -d' ' -f1 "$OUT/$NAME.iso.sha256")"
echo "Clé USB   : sudo dd if=$OUT/$NAME.iso of=/dev/sdX bs=4M status=progress oflag=sync"
