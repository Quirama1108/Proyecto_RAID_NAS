#!/bin/bash
# Prepara el NAS para la demo: RAID 5 persistente con A+B+C, montado en /srv/raid5 y compartido por Samba.
# Borra las particiones de prueba (A, B, C). El disco del sistema no se toca.
# Uso: 07_demo.sh   (idempotente en la configuración; recrea el arreglo si no existe)
set -euo pipefail
DIR=$(dirname "$0"); source "$DIR/config.sh"
PUNTO=/srv/raid5

# 1. Quirk del puente USB del disco C (Initio 13fd:5917): sin UAS se colgaba bajo RAID 5. Persistente.
echo "options usb-storage quirks=13fd:5917:u" | sudo tee /etc/modprobe.d/usb-storage-quirks.conf >/dev/null

# 2. Crear el RAID 5 si no está ya activo
if ! grep -q "^md0 : active raid5" /proc/mdstat; then
  sudo umount "$MNT" 2>/dev/null || true; sudo mdadm --stop "$MD" 2>/dev/null || true
  for d in "$DISCO_A" "$DISCO_B" "$DISCO_C"; do
    m=$(p "$d"); [ "$(readlink -f "$d")" = "$(readlink -f "$DISCO_SO")" ] && { echo "ABORTA: disco del sistema"; exit 1; }
    sudo wipefs -a -q "$m"; sudo mdadm --zero-superblock "$m" 2>/dev/null || true
  done
  sudo mdadm --create "$MD" --run --level=5 --raid-devices=3 --chunk=512 --bitmap=none \
    "$(p "$DISCO_A")" "$(p "$DISCO_B")" "$(p "$DISCO_C")"
  sudo mkfs.ext4 -q -F -L raid5demo "$MD"   # se puede usar mientras sincroniza
fi

# 3. Reensamblar y montar solo al arrancar (nofail: si el arreglo falta, el sistema arranca igual)
sudo sed -i '/^ARRAY /d' /etc/mdadm/mdadm.conf
# Durante la sincronización inicial el 3.er disco figura como repuesto (spares=1): quitarlo o no reensambla bien
sudo mdadm --detail --scan | sed 's/ spares=[0-9]*//' | sudo tee -a /etc/mdadm/mdadm.conf >/dev/null
sudo update-initramfs -u >/dev/null 2>&1
UUID=$(sudo blkid -s UUID -o value "$MD")
sudo sed -i "\|$PUNTO|d" /etc/fstab
echo "UUID=$UUID $PUNTO ext4 defaults,nofail 0 2" | sudo tee -a /etc/fstab >/dev/null
sudo mkdir -p "$PUNTO"; mountpoint -q "$PUNTO" || sudo mount "$PUNTO"
sudo chown "$USER:$USER" "$PUNTO"

# 4. Archivos de muestra con sus huellas, para comprobar en vivo que sobreviven a la falla
mkdir -p "$PUNTO/demo"
if [ ! -f "$PUNTO/demo/sha256.txt" ]; then
  for i in 1 2 3; do head -c 200M /dev/urandom > "$PUNTO/demo/archivo$i.bin"; done
  echo "Si puedes leer esto con un disco fallado, RAID 5 funciona." > "$PUNTO/demo/LEEME.txt"
  (cd "$PUNTO/demo" && sha256sum archivo*.bin LEEME.txt > sha256.txt)
fi

# 5. Recurso Samba [raid5] (copia de seguridad de smb.conf la primera vez)
if ! grep -q "^\[raid5\]" /etc/samba/smb.conf; then
  sudo cp -n /etc/samba/smb.conf /etc/samba/smb.conf.antes_demo
  printf '\n[raid5]\n   path = %s\n   read only = no\n   valid users = %s\n' "$PUNTO" "$USER" | sudo tee -a /etc/samba/smb.conf >/dev/null
fi
# systemctl reload no llega a las sesiones ya abiertas: Windows respondía "no se encuentra el nombre de red"
testparm -s >/dev/null 2>&1 && sudo smbcontrol all reload-config

cat /proc/mdstat; df -h "$PUNTO"
echo "Listo: \\\\<ip>\\raid5 (la sincronización inicial sigue en segundo plano, ~14 min)"
