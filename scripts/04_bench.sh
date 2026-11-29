#!/bin/bash
# Fase D: ejecuta las 4 cargas fio REPS veces, en orden aleatorio (semilla fija), sobre $MNT.
# Uso: 04_bench.sh <nombre_escenario>
set -euo pipefail
source "$(dirname "$0")/config.sh"
ESC=$1; OUT=$DATOS/fio/$ESC; mkdir -p "$OUT"
CARGAS=(seq-lectura seq-escritura rand-lectura rand-escritura)
ARCH=$MNT/fio.dat

opts() {
  case $1 in
    seq-lectura)    echo "--rw=read      --bs=1M --iodepth=16" ;;
    seq-escritura)  echo "--rw=write     --bs=1M --iodepth=16" ;;
    rand-lectura)   echo "--rw=randread  --bs=4k --iodepth=32" ;;
    rand-escritura) echo "--rw=randwrite --bs=4k --iodepth=32" ;;
  esac
}

temperaturas() {  # una fila CSV con la temperatura de cada disco
  local fila="$1,$2,$(date +%s)"
  for d in "$DISCO_A" "$DISCO_B" "$DISCO_C"; do
    fila="$fila,$(sudo smartctl -A "$d" 2>/dev/null | awk '$1==194||$1==190{print $10; exit}' || true)"  # un puente USB colgado no debe matar la corrida
  done
  echo "$fila" >> "$OUT/temperaturas.csv"
}

# Crea el archivo de prueba completo y hace el calentamiento (no se analiza)
sudo fio --name=calentamiento --filename="$ARCH" --size="$TAM_ARCHIVO" --rw=write --bs=1M \
  --direct=1 --ioengine=libaio --iodepth=16 --end_fsync=1 --output-format=json --output="$OUT/calentamiento.json" >/dev/null
echo "rep,carga,epoch,temp_A,temp_B,temp_C" > "$OUT/temperaturas.csv"

RANDOM=$SEMILLA
for rep in $(seq 1 "$REPS"); do
  orden=($(for c in "${CARGAS[@]}"; do echo "$RANDOM $c"; done | sort -n | cut -d' ' -f2))
  for carga in "${orden[@]}"; do
    temperaturas "$rep" "$carga"
    sudo sync; echo 3 | sudo tee /proc/sys/vm/drop_caches >/dev/null
    # shellcheck disable=SC2046
    sudo fio --name="$carga" --filename="$ARCH" --size="$TAM_ARCHIVO" $(opts "$carga") \
      --direct=1 --ioengine=libaio --time_based --runtime="$RUNTIME" --ramp_time="$RAMP" \
      --randrepeat=0 --output-format=json --output="$OUT/${carga}_rep$(printf %02d "$rep").json" >/dev/null
    echo "$(date +%T) $ESC rep $rep/$REPS $carga"
  done
done
sudo chown -R "$USER" "$OUT"
