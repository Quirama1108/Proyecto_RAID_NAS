#!/bin/bash
# Fase B: BORRA los discos A, B y C y crea en cada uno una partición idéntica al inicio.
set -euo pipefail
source "$(dirname "$0")/config.sh"

raiz=$(findmnt -no SOURCE / | sed 's/[0-9]*$//')
for d in "$DISCO_A" "$DISCO_B" "$DISCO_C"; do
  real=$(readlink -f "$d")
  [ -b "$real" ] || { echo "No existe $d"; exit 1; }
  [ "$real" != "$raiz" ] || { echo "ABORTO: $d es el disco del sistema"; exit 1; }
done

sudo mdadm --stop "$MD" 2>/dev/null || true
for d in "$DISCO_A" "$DISCO_B" "$DISCO_C"; do
  echo "Borrando $(readlink -f "$d") ($d)"
  sudo wipefs -a -q "$d"-part* 2>/dev/null || true
  sudo mdadm --zero-superblock "$d"-part* 2>/dev/null || true
  sudo wipefs -a -q "$d"
  printf 'label: gpt\n,%s,L\n' "$TAM_PARTICION" | sudo sfdisk -q "$d"
done
sudo udevadm settle
lsblk -o NAME,SIZE,TYPE "$(readlink -f "$DISCO_A")" "$(readlink -f "$DISCO_B")" "$(readlink -f "$DISCO_C")"
