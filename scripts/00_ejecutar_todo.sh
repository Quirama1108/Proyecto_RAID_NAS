#!/bin/bash
# Ejecuta el experimento completo. Recomendado: nohup ./scripts/00_ejecutar_todo.sh > progreso.log 2>&1 &
set -euo pipefail
DIR=$(dirname "$0")
"$DIR/01_inventario.sh"
"$DIR/02_preparar_discos.sh"
for esc in individual-A individual-B individual-C raid0 raid0-usb; do "$DIR/03_escenario.sh" "$esc"; done
"$DIR/05_fallo.sh" raid1
"$DIR/05_fallo.sh" raid5
echo "FIN $(date)"
