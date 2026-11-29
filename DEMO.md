# Guion de la demo en vivo (≈6 min)

> Demo desde la universidad (NAS en casa, por Tailscale): ver `Guia_demo_universidad.docx`.

Objetivo: mostrar el NAS funcionando y que **RAID 5 sigue sirviendo los archivos con un disco fallado**.

## Antes de la clase (en casa, 20 min antes de salir)
1. Encender el NAS y esperar 1 min. En el PC: `ssh nas cat /proc/mdstat`
   - Debe decir `md0 : active raid5 ... [3/3] [UUU]`.
   - Si no aparece `md0` o no está montado: `ssh nas bash ~/proyecto/scripts/07_demo.sh` y esperar ~14 min a que sincronice.
2. En el Explorador de Windows abrir `\\192.168.1.11\raid5\demo` (credenciales ya guardadas).
3. Dejar abiertas dos ventanas: **Explorador** en esa carpeta y **terminal** con `ssh nas`.
4. Plan B (si no hay red en el salón): la diapositiva 12 tiene los resultados del fallo y `datos/fallo/` las evidencias.

> En la universidad la IP puede cambiar. Si el NAS va en la red de la universidad, buscarlo con `ssh quirama@nas.local` o usar Tailscale: `\\100.75.28.105\raid5`.

## En vivo

| Paso | Qué hacer | Qué decir / qué se ve |
|---|---|---|
| 1 | Explorador: abrir `LEEME.txt` | "Esto está en el NAS, sobre un RAID 5 de tres discos reciclados." |
| 2 | Terminal: `cat /proc/mdstat` | `[3/3] [UUU]`: los tres discos sanos. |
| 3 | Terminal: `A=/dev/disk/by-id/ata-SAMSUNG_HM160HI_S18PJD8S405016-part1` | Disco A, el más lento. |
| 4 | Terminal: `sudo mdadm /dev/md0 --fail $A` | "Simulo que el disco A se dañó." |
| 5 | Terminal: `cat /proc/mdstat` | `[3/2] [_UU]` y `(F)`: arreglo **degradado**. |
| 6 | Explorador: abrir `LEEME.txt` y copiar `archivo1.bin` al escritorio | **Sigue funcionando**: la paridad reconstruye los datos del disco que falta. |
| 7 | Terminal: `cd /srv/raid5/demo && sha256sum -c sha256.txt` | Cuatro `La suma coincide` → ni un bit perdido. |
| 8 | Terminal: `sudo mdadm /dev/md0 --remove $A && sudo mdadm /dev/md0 --add $A` | "Cambio el disco dañado por uno 'nuevo'." |
| 9 | Terminal: `watch -n1 cat /proc/mdstat` (salir con Ctrl+C) | Barra de `recovery`, ~14 min (en el experimento: 847 s). Seguir con las diapositivas; termina solo. |

## Si algo falla en vivo
- `mdadm: Cannot ... busy` en el paso 8 → esperar 2 s y repetir el `--add`.
- El Explorador no abre la carpeta → probar `\\192.168.1.11\nas` (disco de 4 TB) para mostrar Samba y seguir con la terminal.
- El arreglo no vuelve a `[UUU]` antes de terminar la clase → no pasa nada: la reconstrucción continúa con el NAS encendido.
