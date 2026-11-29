# RAID por software en Linux con hardware reutilizado

Proyecto final de Sistemas Operativos (UdeA). Implementa un NAS en Debian 13 y evalúa con diseño experimental el rendimiento y la tolerancia a fallos de RAID 0, 1 y 5 (`mdadm`) frente a un disco individual.

## Hardware usado
| Rol | Disco | Interfaz |
|---|---|---|
| Sistema + NAS (Samba) | Hitachi HDS5C4040ALE630 4 TB | SATA 6 Gb/s |
| A (línea base, en todos los arreglos) | Samsung HM160HI 160 GB | SATA 1,5 Gb/s |
| B | Hitachi HTS545050A7E380 500 GB | SATA 3 Gb/s |
| C | Hitachi HTS543212L9A300 120 GB | USB 3.0 (UAS) |

CPU AMD FX-6300, 16 GB DDR3, Ethernet Gigabit. Detalle completo en `datos/inventario/`.

## Requisitos
Servidor Debian 13 con acceso `sudo`:
```bash
sudo apt install mdadm fio smartmontools sysstat ethtool samba python3-pandas python3-scipy python3-matplotlib
```

## Configuración
Editar `scripts/config.sh` con los IDs de los discos de prueba (`ls -l /dev/disk/by-id/`). **Los discos A, B y C se borran.** El script se niega a tocar el disco del sistema.

## Ejecución
```bash
nohup ./scripts/00_ejecutar_todo.sh > progreso.log 2>&1 &   # ~3,5 h
python3 analisis/analizar.py datos                          # tablas, pruebas y figuras
```

| Script | Qué hace |
|---|---|
| `01_inventario.sh` | SMART, enlaces SATA/USB, red y versiones → `datos/inventario/` |
| `02_preparar_discos.sh` | Borra A, B y C y crea una partición idéntica de 40 GiB al inicio de cada uno |
| `03_escenario.sh <esc>` | Crea el escenario (individual-A/B/C, raid0, raid0-usb, raid1, raid5), espera la sincronización, formatea ext4 y mide |
| `04_bench.sh <esc>` | 4 cargas fio × `REPS` repeticiones en orden aleatorio (semilla fija) |
| `05_fallo.sh <raid1\|raid5>` | Sano → `mdadm --fail` → sha256 → medida degradada → reconstrucción cronometrada → sha256 |

Una corrida corta de prueba: `REPS=1 RUNTIME=3 RAMP=1 TAM_ARCHIVO=1G DATOS=/tmp/piloto ./scripts/03_escenario.sh individual-A`.

## Protocolo de medición
- Cargas: secuencial 1 MiB (iodepth 16) y aleatoria 4 KiB (iodepth 32), lectura y escritura.
- `direct=1` (sin caché de página), `libaio`, 5 s de calentamiento + 20 s medidos, archivo de 4 GiB sobre ext4.
- 10 repeticiones por carga y escenario, en orden aleatorio; caché vaciada antes de cada corrida.
- Nunca se mide durante la sincronización o reconstrucción (`mdadm --wait`).
- Chunk de 512 KiB, sin bitmap (la reconstrucción es completa y comparable).
- Se registran las temperaturas de los discos en cada corrida.

## Análisis estadístico (`analisis/analizar.py`)
Media, mediana, DE, mín/máx e IC 95 % (t de Student); Shapiro-Wilk → ANOVA o Kruskal-Wallis entre escenarios; Welch t y Mann-Whitney U contra la línea base con corrección de Holm; tamaño del efecto g de Hedges. Salidas: `datos/resultados.csv`, `datos/resumen.csv`, `datos/estadistica.md`, `figuras/*.png`.

## Servicios NAS
- SSH solo con clave pública; `PasswordAuthentication no`.
- Samba: recurso `\\<ip>\nas` → `/srv/nas` en el disco de 4 TB (fuera del RAID experimental).
- Velocidad de Samba desde Windows (guardar antes las credenciales del recurso): `powershell -File scripts\06_samba.ps1 -N 5 -MiB 1024` → `datos/samba/samba.csv`. Comprobar que el cliente usa el enlace esperado (con Wi-Fi y cable a la vez, la sesión SMB puede quedar en el Wi-Fi).
