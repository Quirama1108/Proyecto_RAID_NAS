#!/bin/bash
# Fases C y D: monta un escenario, ejecuta el benchmark y lo desmonta.
# Uso: 03_escenario.sh <individual-A|individual-B|individual-C|raid0|raid0-usb|raid1|raid5> [--mantener]
set -euo pipefail
DIR=$(dirname "$0"); source "$DIR/config.sh"
ESC=$1; MANTENER=${2:-}

limpiar() {
  sudo umount "$MNT" 2>/dev/null || true
  sudo mdadm --stop "$MD" 2>/dev/null || true
}

crear_raid() {  # nivel, miembros...
  local nivel=$1; shift
  limpiar
  for m in "$@"; do sudo wipefs -a -q "$m"; sudo mdadm --zero-superblock "$m" 2>/dev/null || true; done
  local chunk=(--chunk=512); [ "$nivel" = 1 ] && chunk=()  # RAID 1 no admite --chunk
  sudo mdadm --create "$MD" --run --level="$nivel" --raid-devices=$# "${chunk[@]}" --bitmap=none "$@"
  # No medir durante la sincronización inicial (protocolo 9.4)
  # --wait solo no basta: justo tras --create la recuperación de RAID 5 aún no aparece y sale al instante
  sleep 5; while grep -qE 'resync|recovery' /proc/mdstat; do sleep 10; done
  sudo mdadm --detail "$MD" > "$DATOS/fio/$ESC/mdadm_detail.txt"
  cat /proc/mdstat > "$DATOS/fio/$ESC/mdstat.txt"
  echo "$MD"
}

mkdir -p "$DATOS/fio/$ESC"
case $ESC in
  individual-A) DEV=$(p "$DISCO_A") ;;
  individual-B) DEV=$(p "$DISCO_B") ;;
  individual-C) DEV=$(p "$DISCO_C") ;;
  raid0)     DEV=$(crear_raid 0 "$(p "$DISCO_A")" "$(p "$DISCO_B")" | tail -1) ;;
  raid0-usb) DEV=$(crear_raid 0 "$(p "$DISCO_A")" "$(p "$DISCO_C")" | tail -1) ;;
  raid1)     DEV=$(crear_raid 1 "$(p "$DISCO_A")" "$(p "$DISCO_B")" | tail -1) ;;
  raid5)     DEV=$(crear_raid 5 "$(p "$DISCO_A")" "$(p "$DISCO_B")" "$(p "$DISCO_C")" | tail -1) ;;
  *) echo "Escenario desconocido: $ESC"; exit 1 ;;
esac

# ext4 sin inicialización diferida: evita escrituras de fondo que sesgan las medidas
sudo mkfs.ext4 -q -F -E lazy_itable_init=0,lazy_journal_init=0 "$DEV"
sudo mkdir -p "$MNT"; sudo mount "$DEV" "$MNT"
sudo blockdev --getsize64 "$DEV" > "$DATOS/fio/$ESC/capacidad_bytes.txt"
df -B1 "$MNT" | tail -1 > "$DATOS/fio/$ESC/df.txt"

"$DIR/04_bench.sh" "$ESC"

[ "$MANTENER" = "--mantener" ] || limpiar
