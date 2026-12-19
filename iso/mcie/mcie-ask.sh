#!/bin/sh
# MCIE ARK Server Manager — écrans d'information de l'installeur Debian.
# Lancé par partman/early_command (avant le partitionnement).
. /usr/share/debconf/confmodule
debconf-loadtemplate mcie /mcie-di/mcie.templates

db_fset mcie/welcome seen false
db_input critical mcie/welcome || true
db_go || true

RAMHAVE=$(awk '/MemTotal/{printf "%.1f", $2/1048576}' /proc/meminfo)
CPUS=$(grep -c ^processor /proc/cpuinfo)

while true; do
  db_fset mcie/players seen false; db_input critical mcie/players || true; db_go || true
  db_get mcie/players; PLAYERS=${RET:-30}
  db_fset mcie/map seen false; db_input critical mcie/map || true; db_go || true
  db_get mcie/map; MAP=${RET:-TheIsland}

  case "$MAP" in
    TheIsland) BASE=4.5; MAPNAME="The Island" ;;
    TheCenter) BASE=4; MAPNAME="The Center" ;;
    ScorchedEarth_P) BASE=4; MAPNAME="Scorched Earth" ;;
    Ragnarok) BASE=5; MAPNAME="Ragnarok" ;;
    Aberration_P) BASE=4; MAPNAME="Aberration" ;;
    Extinction) BASE=4; MAPNAME="Extinction" ;;
    Valguero_P) BASE=4; MAPNAME="Valguero" ;;
    Genesis) BASE=6; MAPNAME="Genesis 1" ;;
    CrystalIsles) BASE=6.5; MAPNAME="Crystal Isles" ;;
    Gen2) BASE=12.5; MAPNAME="Genesis 2" ;;
    LostIsland) BASE=7; MAPNAME="Lost Island" ;;
    Fjordur) BASE=5; MAPNAME="Fjordur" ;;
    *) BASE=6; MAPNAME="$MAP" ;;
  esac
  eval "$(awk -v b="$BASE" -v p="$PLAYERS" -v h="$RAMHAVE" 'BEGIN{
    mn=b+p*0.10+1; rc=(b+p*0.15+1)*1.25;
    split("4 8 12 16 24 32 48 64 96 128",s," "); st=128; for(i=1;i<=10;i++) if(s[i]>=rc){st=s[i];break}
    printf "PMIN=%.1f PMAX=%.1f RAMMIN=%.1f RAMREC=%.1f RAMSTD=%d ", p*0.10, p*0.15, mn, rc, st;
    printf "LEVEL=%s\n", (h>=rc)?"ok":((h>=mn)?"juste":"bas") }')"
  case "$LEVEL" in
    ok) VERDICT="=> OK : la mémoire est suffisante." ;;
    juste) VERDICT="=> ATTENTION : suffisant pour lancer le jeu, mais sans marge." ;;
    *) VERDICT="=> INSUFFISANT : il manque de la mémoire pour cette configuration." ;;
  esac
  for t in mcie/requirements mcie/lowram; do
    for v in PLAYERS MAPNAME BASE PMIN PMAX RAMMIN RAMREC RAMSTD RAMHAVE CPUS VERDICT; do
      eval "db_subst $t $v \"\$$v\""
    done
  done
  db_fset mcie/requirements seen false; db_input critical mcie/requirements || true; db_go || true

  [ "$LEVEL" != "bas" ] && break
  db_fset mcie/lowram seen false; db_input critical mcie/lowram || true; db_go || true
  db_get mcie/lowram; [ "$RET" = "true" ] && break
done

cat > /tmp/mcie-choice <<CONF
# Choix faits pendant l'installation de l'ISO MCIE ARK Server Manager
MCIE_PLAYERS=$PLAYERS
MCIE_MAP=$MAP
MCIE_RAM_LEVEL=$LEVEL
CONF
exit 0
