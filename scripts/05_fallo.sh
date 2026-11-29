#!/bin/bash
# Fase E: fallo controlado. Mide sano -> falla lógica de un miembro -> integridad -> degradado -> reconstrucción.
# Uso: 05_fallo.sh <raid1|raid5>
set -euo pipefail
DIR=$(dirname "$0"); source "$DIR/config.sh"
ESC=$1; OUT=$DATOS/fallo/$ESC; mkdir -p "$OUT"
VICTIMA=$(p "$DISCO_A")

"$DIR/03_escenario.sh" "$ESC" --mantener            # crea, sincroniza y mide el arreglo sano

# Datos descartables + sumas de comprobación
sudo mkdir -p "$MNT/integridad"
for i in 1 2 3 4; do sudo dd if=/dev/urandom of="$MNT/integridad/f$i.bin" bs=1M count=512 status=none; done
(cd "$MNT/integridad" && sha256sum f*.bin) > "$OUT/sha256_antes.txt"

sudo mdadm "$MD" --fail "$VICTIMA"; sudo mdadm "$MD" --remove "$VICTIMA"
sudo mdadm --detail "$MD" > "$OUT/detail_degradado.txt"; cat /proc/mdstat > "$OUT/mdstat_degradado.txt"
sync; echo 3 | sudo tee /proc/sys/vm/drop_caches >/dev/null
(cd "$MNT/integridad" && sha256sum -c "$OUT/sha256_antes.txt") > "$OUT/sha256_degradado.txt"

"$DIR/04_bench.sh" "$ESC-degradado"

# Reconstrucción completa (sin bitmap) y su duración
sudo mdadm --zero-superblock "$VICTIMA"
inicio=$(date +%s); sudo mdadm "$MD" --add "$VICTIMA"
sleep 5; while grep -qE 'resync|recovery' /proc/mdstat; do sleep 5; done; fin=$(date +%s)  # --wait sale antes si la recuperación aún no arrancó
echo "segundos_reconstruccion,$((fin-inicio))" > "$OUT/reconstruccion.csv"
sudo mdadm --detail "$MD" > "$OUT/detail_reconstruido.txt"
sync; echo 3 | sudo tee /proc/sys/vm/drop_caches >/dev/null
(cd "$MNT/integridad" && sha256sum -c "$OUT/sha256_antes.txt") > "$OUT/sha256_reconstruido.txt"

sudo umount "$MNT"; sudo mdadm --stop "$MD"
echo "$ESC: reconstrucción en $((fin-inicio)) s"
