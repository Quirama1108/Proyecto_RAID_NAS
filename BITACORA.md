# Bitácora — Proyecto RAID por software / NAS en Linux

Anteproyecto: `Anteproyecto_RAID_NAS_Linux.docx.pdf` (Sistemas Operativos, UdeA, oct 2026).

## Estado actual (actualizar en cada sesión)

**Fase:** experimento terminado, informe y presentación listos (29-nov). NAS preparado para la demo: RAID 5 persistente en `/srv/raid5`, compartido como `\\192.168.1.11\raid5` (`scripts/07_demo.sh`, guion en `DEMO.md`). Repositorio: https://github.com/Quirama1108/Proyecto_RAID_NAS

> Las listas de abajo son el plan original (28-nov); lo realmente hecho está en el **Registro de sesiones**.

Acceso: `ssh nas` desde el PC principal (quirama@192.168.1.11, solo clave, sudo sin contraseña).

**Pendiente de confirmar:**
- [ ] ¿Sigue disponible el SSD para el sistema operativo? (decide dónde va Debian)
- [ ] ¿Los 3 discos de portátil son SATA (no IDE)?
- [ ] ¿La fuente de 350 W tiene suficientes conectores de alimentación SATA?
- [x] ¿El disco de 4 TB tiene datos? **Sí, ~215 GiB** (D:, NTFS, GPT, una sola partición, 3,5 TB libres). Se decidió poner Debian en él.
- [x] El de 4 TB va **por SATA directo** al FX-6300. Aplica el riesgo de sectores (ver más abajo).
- [x] Placa: **ASUS M5A97 R2.0** (AMD 970 + SB950, 6 puertos SATA 6 Gb/s). Tiene UEFI → instalar en **modo UEFI**.
- [ ] En la BIOS: todos los puertos SATA en **AHCI**, incluido "SATA Port 5-6 mode" (en esta placa puede venir en IDE).
- [ ] ¿Qué contienen los discos de portátil? (respaldar antes de usar)

## Dos equipos (importante)

- **PC principal (Windows, donde trabaja Claude):** aquí está ahora el de 4 TB (D:, por USB). Aquí se hace el respaldo, se reduce D: y se graba la USB. Discos: C: NVMe Kingston de 1 TB, S: Hitachi de 2 TB, Q: WD Green SSD de 480 GB, K: ADATA SP600 de 256 GB.
- **Torre del proyecto (FX-6300 / ASUS M5A97 R2.0):** el servidor Debian. El de 4 TB se pasa allá por SATA. Claude no tiene acceso a esa torre; ahí el usuario hace los pasos y pega lo que salga en pantalla (hasta que haya SSH).

## Hardware

| Componente | Detalle | Rol |
|---|---|---|
| CPU | AMD FX-6300 | — |
| RAM | 2 × 8 GB DDR3 | — |
| GPU | NVIDIA GeForce GT 430 (GF108), verificada con lspci | Solo para la instalación |
| Fuente | 350 W genérica | Revisar conectores |
| SSD | ¿disponible? | Sistema operativo (plan original) |
| HDD 4 TB | — | NAS + respaldos. **Fuera del RAID** |
| HDD portátil 120 GB | — | Miembro del RAID |
| HDD portátil 160 GB | — | Miembro del RAID |
| HDD portátil 500 GB | — | Miembro del RAID |

## Decisiones tomadas

1. **Sistema operativo:** Debian 13.8.0 amd64 netinst, sin escritorio; marcar "SSH server" y "utilidades estándar".
   - ISO: `C:\Users\Quirama\Downloads\debian-13.8.0-amd64-netinst.iso`
   - SHA256 verificado contra el oficial: `3770c7a54890f7574a68a8b402e553806a81d6bccfb379554caad3a9a857931e` ✅
2. **Dónde va el sistema operativo:** en el SSD; si no hay SSD, en el de 4 TB (unos 50 GB para `/` y el resto en ext4 para `/srv`). Nunca en un disco del RAID, para no contaminar las mediciones.
3. **RAID con discos desiguales:** en cada disco de portátil, una partición del mismo tamaño (~110 GB), **al inicio del disco**. Así se pueden hacer disco individual, RAID 0, RAID 1 y RAID 5.
   - Capacidad útil aprox.: individual ~110, RAID 0 ~220, RAID 1 ~110, RAID 5 ~220 GB.
   - Medir cada disco por separado y anotar en el informe que son heterogéneos.
4. **Disco de 4 TB:** no entra al RAID. Respaldos en `/srv/backup/` y la carpeta compartida por Samba.

## Orden de ejecución acordado

1. Grabar el ISO en una USB (Rufus o balenaEtcher).
2. Instalar Debian **con solo el disco de destino conectado**.
3. Conectar los discos de portátil, montarlos y copiar su contenido a `/srv/backup/` en el de 4 TB.
4. Fase A: `smartctl -a` y pruebas de diagnóstico; descartar discos defectuosos.
5. Fases B a F del anteproyecto (línea base, RAID 0/1/5, fio, fallos simulados, Samba, SSH, Tailscale).

## Disco de 4 TB — datos técnicos y riesgos (2026-11-28)

- Está conectado por USB con un puente **ASMedia ASMT 2105**. GPT, 1 partición NTFS "Nuevo vol" (D:), ~215 GiB usados.
- ⚠️ **Sector lógico de 4096 bytes reportado por el puente USB.** Muchos puentes USB traducen los discos de más de 2 TB a 4K. Si el disco va por SATA directo y es 512e, la tabla de particiones **no se va a leer** y el disco aparecerá "vacío". Los datos no se borran, pero si se acepta "inicializar" o "formatear" sí se pierden.
- Medida acordada: **respaldar D: completo antes de tocar nada**. Destino: S: (HDD Hitachi de 2 TB, 257 GiB libres). Alternativa: C: (233 GiB libres).

### Plan para el disco de 4 TB
1. `robocopy` de D: a S:\Respaldo_D_4TB y verificar que coincidan la cantidad de archivos y el tamaño.
2. En Windows: reducir D: unos 100 GB desde Administración de discos (no destructivo) para dejar espacio sin asignar al final.
3. Instalar Debian en ese espacio libre con particionado **manual**, **sin formatear la partición NTFS**.
   - **Elegido UEFI** (M5A97 R2.0): ESP de 512 MB (FAT32) + `/` ext4 (~90 GB) + swap de 4 GB.
   - USB grabada con Rufus en "GPT / UEFI". Arrancarla con F8 eligiendo la opción **"UEFI: <USB>"**.
4. Si al pasar el disco a SATA la partición NTFS no aparece, **no inicializar**: crear particiones nuevas y restaurar desde el respaldo.

## Plan por fases (2026-11-29)

Basado en el anteproyecto (sección 9). ✅ = hecho. Cada fase deja evidencias en `resultados/` (en el PC) para el informe.

**Distribución real de discos** (cambia respecto al anteproyecto, documentarlo como limitación):

| Dispositivo | Disco | Tamaño | Interfaz real | SMART (29-nov) |
|---|---|---|---|---|
| sda | Hitachi HDS5C4040ALE630 | 4 TB | SATA 6 Gb/s | OK — sistema operativo (no hubo SSD) |
| sdb | Samsung HM160HI | 160 GB | SATA **1,5 Gb/s** | PASSED, **28 sectores reasignados** |
| sdc | Hitachi HTS545050A7E380 | 500 GB | SATA 3 Gb/s (puerto eSATA/USB superior) | OK |
| sdd | Hitachi HTS543212L9A300 | 120 GB | **USB 3.0 (UAS)** | PASSED, **19 sectores pendientes** |

### Fase A — Inventario y diagnóstico
- [ ] Guardar `smartctl -a` de cada disco (evidencia).
- [ ] Prueba SMART larga (`smartctl -t long`) en sdb y sdd; decidir si sdd es apto (sectores pendientes).
- [ ] Confirmar que el contenido de sdb/sdc/sdd es descartable (o copiarlo a `/srv/backup/`).
- [ ] Temperaturas en reposo y en carga; anotar enlaces SATA (6 / 3 / 1,5 Gb/s) y USB.
- [ ] Ethernet: velocidad negociada (`ethtool`) y prueba `iperf3` PC↔NAS.
- [ ] Diagrama de conexiones.

### Fase B — Línea base (disco individual)
- [x] Debian 13 instalado, actualizado, SSH con clave.
- [ ] Instalar `fio`, `sysstat`, `iperf3`, `ethtool`, `lm-sensors`.
- [ ] Crear en sdb, sdc y sdd **una partición idéntica de ~110 GB al inicio** del disco.
- [ ] Medir **cada disco por separado** con el mismo perfil fio (ver Fase D).

### Fase C — Topologías RAID (una a la vez)
- [ ] RAID 0 (2 discos) → medir → desmontar.
- [ ] RAID 1 (2 discos) → esperar sincronización → medir → desmontar.
- [ ] RAID 5 (3 discos) → esperar sincronización → medir → desmontar.
- Registrar `mdadm --detail` y `/proc/mdstat` de cada una.

### Fase D — Protocolo de medición (fio)
- Perfiles fijos: secuencial 1 MiB lectura/escritura; aleatorio 4 KiB lectura/escritura (iodepth 32); `direct=1`; archivo de 20 GiB (> 16 GB de RAM); 60 s; 1 calentamiento + **≥10 repeticiones**, en **orden aleatorio** de cargas; salida JSON.
- Script único reutilizado en todos los escenarios; también se registran CPU (`iostat`/`mpstat`) y temperatura.
- Estadísticas: media, mediana, mín, máx, desviación y % frente a la línea base.
- **Certeza estadística (exigida por el enunciado; reemplaza el "no se establecerá significación" del anteproyecto):**
  - Intervalos de confianza del 95 % por escenario.
  - Normalidad con Shapiro-Wilk → si es normal, **ANOVA + Tukey**; si no, **Kruskal-Wallis + Dunn**.
  - Comparación de cada RAID contra el disco individual con **Welch t** (o Mann-Whitney) y **tamaño del efecto**.
  - Experimentos extra como **diseño factorial 2^k** (ej.: chunk × disco USB), con su ANOVA.
  - Cálculo del tamaño de muestra con una corrida piloto (si la varianza es alta, subir a 30 repeticiones).
  - Sección de **fuentes de error**: caché, temperatura, sectores dañados, USB, orden de ejecución.

### Fase E — Fallos controlados
- [ ] RAID 1 y RAID 5: `mdadm --fail` + `--remove`, comprobar sumas `sha256` de los archivos de prueba, medir el rendimiento **en modo degradado**, volver a añadir el disco y **cronometrar la reconstrucción**.

### Fase F — NAS y acceso remoto
- [x] SSH con clave.
- [ ] Samba con un usuario y una carpeta en el de 4 TB; medir la transferencia desde Windows.
- [ ] Tailscale en el NAS y en un cliente; probar desde fuera de la red local (por ejemplo, con los datos del móvil), sin abrir puertos.

### Experimentos extra (énfasis del profesor en experimentar)
Cada uno cambia **una sola variable**:
1. **Efecto de la interfaz:** el mismo RAID con y sin el disco USB (sdd) → ¿cuánto frena el miembro más lento?
2. **Tamaño de chunk** en RAID 0/5: 64 KiB vs 512 KiB.
3. **Rendimiento degradado** frente a sano (RAID 1/5).
4. **Reconstrucción bajo carga:** tiempo de resync con y sin fio corriendo; efecto de `speed_limit_min/max`.
5. **Bitmap de escritura** (`--bitmap=internal` frente a `none`): costo en escritura frente a velocidad de resincronización.
6. **Caché del SO:** la misma prueba con `direct=1` y `direct=0` → muestra por qué los benchmarks “mienten”.
7. **Red frente a disco:** comparar la velocidad de Samba con fio local e iperf3 → identificar el cuello de botella.

### Entregables según el enunciado (`ProyectoFinalSO.pdf`)
- [ ] **Repositorio git** con README (requisitos, instalación, cómo ejecutar): `scripts/` (preparación de discos, creación de RAID, corridas fio), `fio/` (perfiles), `analisis/` (Python: pandas + scipy + matplotlib), `datos/` (JSON crudos), `figuras/`.
- [ ] **Informe IEEE de máx. 6 páginas** (plantilla Overleaf): Introducción, Marco teórico, Metodología, Implementación, Protocolo de experimentación (herramientas justificadas), Resultados (estadística + fuentes de error), Conclusiones, Referencias.
- [ ] **Presentación de 20 min con demo en vivo**: Samba desde Windows + fallar un disco del RAID 5 en vivo y mostrar que los archivos siguen intactos.
- [ ] Equipo de **2 personas** (el anteproyecto tiene solo un autor) → confirmar.
- [ ] Fechas reales de entrega (las del PDF, marzo-junio de 2026, ya pasaron) → confirmar.

### Fase G — Análisis e informe
- [ ] Tablas y gráficos (secuencial, IOPS, latencia p95, CPU), con capacidad útil y tolerancia a fallos.
- [ ] Contrastar las hipótesis H1, H2, H3 y H0; limitaciones (discos heterogéneos, USB, sectores dañados, sin SSD).

## Registro de sesiones

### 2026-11-29 (tarde) — resultados, informe y demo
- **Incidentes de la corrida:** (1) 02:40, RAID 1 falló al crearse: `--chunk` no se admite en nivel 1 → corregido en `03_escenario.sh`. (2) RAID 5: el puente USB del disco C (Initio 13fd:5917) se colgaba con UAS → UAS desactivado (`usb-storage quirks=13fd:5917:u`). (3) `mdadm --wait` salía antes de que arrancara la recuperación de RAID 5 → bucle sobre `/proc/mdstat`. Intentos fallidos guardados en el NAS en `~/proyecto/datos/descartado/`.
- **Experimento completo** (FIN 12:14): 9 escenarios × 4 cargas × 10 repeticiones. Fallo controlado: integridad SHA-256 4/4 en RAID 1 y RAID 5; reconstrucción de 40 GiB en 664 s (RAID 1) y 847 s (RAID 5).
- Hallazgos: en RAID 0 y 5 el secuencial ≈ (discos de datos) × (miembro más lento); RAID 5 −21 % de IOPS en escritura aleatoria y −50 % en lectura aleatoria degradado; RAID 1 degradado más rápido porque la víctima (A) era el disco lento.
- Análisis (`analisis/analizar.py`): IC 95 %, Kruskal-Wallis/ANOVA, Welch y Mann-Whitney con Holm, g de Hedges, 7 pares con IC de la diferencia, equivalencia ±5 % para H2.
- Revisión contra el enunciado y el anteproyecto (agente revisor): se corrigieron cifras, se añadieron fuentes de error, la diapositiva de evidencia estadística y la justificación de los cambios de diseño. Informe IEEE: 4 páginas (MiKTeX local).
- **Samba** (`scripts/06_samba.ps1`, 1 GiB × 5): bajada 11,26 ± 0,11 MiB/s, subida 10,9 ± 1,2 MiB/s = 94 % de un enlace de 100 Mb/s. El cable casero del PC negocia 100 Mb/s; por Wi-Fi fue peor (2,8/4,5 MiB/s). Trampa: con Wi-Fi y cable a la vez, la sesión SMB quedó pegada al Wi-Fi.
- **Demo preparada** (`scripts/07_demo.sh`): quirk USB persistente en `/etc/modprobe.d/` (y en initramfs), RAID 5 en `mdadm.conf` y `fstab` (`nofail`), recurso Samba `[raid5]` con archivos de muestra y `sha256.txt`. Trampa: `systemctl reload smbd` no bastó; hizo falta `smbcontrol all reload-config`.
- Repositorio publicado en GitHub (público).
- **Prueba de reinicio del NAS** ✅: tras reiniciar volvieron solos el RAID 5 (`[UUU]`), el montaje en `/srv/raid5`, el quirk USB (`usb-storage`, no UAS) y Samba; SHA-256 4/4. El disco USB cambió de nombre (`sdd` → `sde`): sin efecto, todo usa `/dev/disk/by-id`.
- **Demo desde la universidad** (otro portátil Windows; el NAS se queda en casa): acceso por Tailscale (`100.75.28.105`). Se activó **Tailscale SSH** (`tailscale set --ssh`, lo ejecutó el usuario) para entrar sin copiar claves; el acceso por la red local sigue solo con clave. Guía paso a paso en `Guia_demo_universidad.docx`.
- Pendiente: ensayar desde el portátil con datos del celular y grabar un video de respaldo (plan B).

### 2026-11-29
- Debian 13 se instaló en **todo el disco de 4 TB** (EFI + ext4 `/` + swap), no en los 100 GB libres. La partición NTFS se perdió, pero **el respaldo está en `S:\Respaldo_D_4TB`**.
- Fallo de red durante la instalación: era el **cable Ethernet**. Al cambiarlo funcionó (IP 192.168.1.11 por DHCP, NetworkManager).
- SSH solo con clave, sudo sin contraseña, arranque sin escritorio (GNOME instalado pero no arranca), suspensión desactivada. Reinicio probado sin monitor ✅.
- Instalados: mdadm, smartmontools, samba, avahi-daemon, rsync.
- 3 discos de portátil detectados: sdb (160 GB, SATA), sdc (500 GB, SATA), sdd (120 GB, USB 3.0). SMART inicial en la tabla del plan.
- Enunciado leído (`ProyectoFinalSO.pdf`): entrega **lunes 30-nov**, proyecto individual. Plan comprimido a 1 día.
- Discos A, B y C borrados; partición de 40 GiB en cada uno (`scripts/02_preparar_discos.sh`).
- Corrida piloto OK → **experimento completo lanzado a las 00:50** en el NAS (`progreso.log`), estimado ~3,5 h.
- Samba `\\192.168.1.11\nas` → `/srv/nas` ✅. Tailscale (NAS 100.75.28.105) ✅. Acceso remoto por **4G** verificado con ping directo y captura SMB (`figuras/samba_remoto_tailscale.jpg`).
- SMART detallado (`datos/inventario/smart_*.txt`):
  - SO 4 TB: sano; 1 error CRC de interfaz (cable).
  - A Samsung: 28 sectores reasignados, 11 errores incorregibles reportados, 8 errores ATA.
  - B Hitachi 500: sin sectores malos; 24 errores ATA en el registro (el atributo 187 trae un valor crudo ilegible, propio del fabricante).
  - C Hitachi 120 (USB): **el peor**: 19 sectores pendientes, 563 eventos de reasignación, 203 errores ATA.
  - Todos dicen "PASSED", pero eso solo indica que no han cruzado el umbral del fabricante. Esto se menciona en el informe como fuente de error.

### 2026-11-28 (cont.)
- ✅ **Respaldo de D: completo** en `S:\Respaldo_D_4TB`: 20 223 archivos y 327 carpetas, 174,6 GB, **0 fallidos**, en 32 min (~98 MB/s). Log en `S:\respaldo_D.log`.
- ✅ **D: reducida 100 GB.** NTFS ahora de 3 893 GB (3 626 GiB), con **100 GiB sin asignar al final** del disco. D: sigue sana y con los 20 223 archivos. Log en `reducir_D.log`.
  - No se copió la papelera de D: (`$RECYCLE.BIN`, **40 GB**) ni "System Volume Information". Por eso la diferencia con los ~215 GB usados.
- Rufus 4.16 instalado con winget. USB de instalación: **"DISPO 4GB"** (E:, 3,7 GB, estaba vacía). Grabación: GPT / UEFI (no CSM) en modo DD.

### 2026-11-28
- Se leyó el anteproyecto, se eligió Debian 13.8.0 y se verificó el ISO.
- Se definieron los discos (120/160/500 GB para el RAID, 4 TB para el NAS) y la estrategia de particiones de ~110 GB.
