# Configuración común. Discos por ID estable (los nombres sdX pueden cambiar al reiniciar).
DISCO_A=/dev/disk/by-id/ata-SAMSUNG_HM160HI_S18PJD8S405016            # 160 GB, SATA 1,5 Gb/s
DISCO_B=/dev/disk/by-id/ata-Hitachi_HTS545050A7E380_TE85113Q0MMZVR      # 500 GB, SATA 3 Gb/s
DISCO_C=/dev/disk/by-id/ata-Hitachi_HTS543212L9A300_081002FB0B00LGCL5ZAA # 120 GB, USB 3.0
DISCO_SO=/dev/disk/by-id/ata-Hitachi_HDS5C4040ALE630_PL1321LAG2HM6H     # 4 TB, sistema: NUNCA tocar

TAM_PARTICION=40GiB   # igual en todos los discos -> escenarios comparables
MD=/dev/md0
MNT=/mnt/prueba
DATOS=${DATOS:-$HOME/proyecto/datos}

# Protocolo fio (idéntico en todos los escenarios)
REPS=${REPS:-10}
RUNTIME=${RUNTIME:-20}
RAMP=${RAMP:-5}
TAM_ARCHIVO=${TAM_ARCHIVO:-4G}   # con direct=1 la caché de página no interviene
SEMILLA=${SEMILLA:-2026}

p() { echo "$1-part1"; }   # partición 1 de un disco
