#!/bin/bash
# Fase A: guarda evidencias de hardware y software (SMART, discos, red, versiones).
set -euo pipefail
source "$(dirname "$0")/config.sh"
OUT=$DATOS/inventario; mkdir -p "$OUT"

for d in A B C SO; do
  var=DISCO_$d; sudo smartctl -a "${!var}" > "$OUT/smart_$d.txt" || true   # smartctl devuelve !=0 si hay avisos
done
lsblk -o NAME,SIZE,TYPE,FSTYPE,MODEL,TRAN,SERIAL,ROTA > "$OUT/lsblk.txt"
for l in /sys/class/ata_link/*; do echo "$(basename "$l") $(cat "$l/sata_spd")"; done > "$OUT/enlaces_sata.txt"
lsusb -t > "$OUT/usb.txt"
IF=$(ip route | awk '/default/{print $5; exit}')
sudo ethtool "$IF" > "$OUT/ethtool.txt"
{ uname -a; grep PRETTY /etc/os-release; fio --version; sudo mdadm --version 2>&1; lscpu | grep -E "Model name|^CPU\(s\)"; free -h; } > "$OUT/sistema.txt"
echo "Inventario en $OUT"
