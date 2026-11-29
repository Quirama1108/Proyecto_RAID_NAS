# Análisis estadístico

Nivel de significancia α = 0.05. Línea base: `individual-A`. Normalidad: Shapiro-Wilk. Global: ANOVA de una vía (si todos los grupos son normales) o Kruskal-Wallis. Contra la línea base: Welch t y Mann-Whitney U, con corrección de Holm; tamaño del efecto: g de Hedges.

## rand-escritura

**IOPS** — Kruskal-Wallis: estadístico = 86.57, p = 2.31e-15 → hay diferencias entre escenarios.

| Escenario vs base | Media | Base | Δ % | g Hedges | p Welch (Holm) | p Mann-Whitney (Holm) |
|---|---|---|---|---|---|---|
| individual-B | 138.72 | 161.92 | -14.3 | -7.01 | 1.57e-08 * | 1.46e-03 * |
| individual-C | 189.11 | 161.92 | +16.8 | 12.91 | 1.68e-13 * | 1.46e-03 * |
| raid0 | 325.31 | 161.92 | +100.9 | 45.91 | 1.13e-16 * | 1.46e-03 * |
| raid0-usb | 333.06 | 161.92 | +105.7 | 26.03 | 5.69e-13 * | 1.46e-03 * |
| raid1 | 151.03 | 161.92 | -6.7 | -2.89 | 8.17e-05 * | 1.46e-03 * |
| raid1-degradado | 154.80 | 161.92 | -4.4 | -1.70 | 2.56e-03 * | 1.46e-03 * |
| raid5 | 127.72 | 161.92 | -21.1 | -26.67 | 2.48e-20 * | 1.46e-03 * |
| raid5-degradado | 93.91 | 161.92 | -42.0 | -62.68 | 7.84e-19 * | 1.46e-03 * |

**Latencia p95 (ms)** — Kruskal-Wallis: estadístico = 81.89, p = 2.04e-14 → hay diferencias entre escenarios.

| Escenario vs base | Media | Base | Δ % | g Hedges | p Welch (Holm) | p Mann-Whitney (Holm) |
|---|---|---|---|---|---|---|
| individual-B | 432.85 | 578.39 | -25.2 | -3.37 | 1.15e-05 * | 1.35e-03 * |
| individual-C | 380.84 | 578.39 | -34.2 | -4.83 | 1.72e-06 * | 1.35e-03 * |
| raid0 | 219.99 | 578.39 | -62.0 | -8.90 | 1.77e-08 * | 1.35e-03 * |
| raid0-usb | 309.43 | 578.39 | -46.5 | -6.06 | 1.66e-08 * | 1.35e-03 * |
| raid1 | 375.39 | 578.39 | -35.1 | -4.68 | 4.66e-07 * | 1.35e-03 * |
| raid1-degradado | 364.49 | 578.39 | -37.0 | -4.89 | 2.62e-07 * | 1.35e-03 * |
| raid5 | 446.90 | 578.39 | -22.7 | -2.32 | 7.47e-05 * | 1.73e-03 * |
| raid5-degradado | 629.15 | 578.39 | +8.8 | 1.12 | 2.02e-02 * | 2.76e-02 * |

**Pares (IOPS)** — Welch con Holm dentro de la carga; IC 95 % de Δ en % de la referencia.

| Escenario | Referencia | Δ % | IC 95 % de Δ | g Hedges | p Welch (Holm) |
|---|---|---|---|---|---|
| raid0-usb | raid0 | +2.4 | [+0.3, +4.5] | 1.06 | 5.52e-02 |
| raid1 | individual-A | -6.7 | [-8.9, -4.5] | -2.89 | 1.23e-04 * |
| raid1-degradado | raid1 | +2.5 | [-0.7, +5.7] | 0.69 | 1.23e-01 |
| raid1-degradado | individual-B | +11.6 | [+8.3, +14.9] | 3.13 | 6.11e-06 * |
| raid5 | individual-B | -7.9 | [-10.2, -5.7] | -3.39 | 4.90e-05 * |
| raid5-degradado | raid5 | -26.5 | [-27.1, -25.9] | -39.76 | 1.64e-18 * |
| raid5 | raid0 | -60.7 | [-61.8, -59.7] | -56.55 | 1.19e-16 * |

## rand-lectura

**IOPS** — Kruskal-Wallis: estadístico = 85.67, p = 3.52e-15 → hay diferencias entre escenarios.

| Escenario vs base | Media | Base | Δ % | g Hedges | p Welch (Holm) | p Mann-Whitney (Holm) |
|---|---|---|---|---|---|---|
| individual-B | 188.01 | 108.99 | +72.5 | 15.27 | 3.39e-11 * | 1.46e-03 * |
| individual-C | 183.86 | 108.99 | +68.7 | 35.84 | 1.22e-15 * | 1.46e-03 * |
| raid0 | 226.53 | 108.99 | +107.8 | 52.84 | 7.55e-17 * | 1.46e-03 * |
| raid0-usb | 229.18 | 108.99 | +110.3 | 38.85 | 3.74e-15 * | 1.46e-03 * |
| raid1 | 237.96 | 108.99 | +118.3 | 49.43 | 3.90e-16 * | 1.46e-03 * |
| raid1-degradado | 188.34 | 108.99 | +72.8 | 54.66 | 1.49e-19 * | 1.46e-03 * |
| raid5 | 303.48 | 108.99 | +178.4 | 54.21 | 5.22e-16 * | 1.46e-03 * |
| raid5-degradado | 152.53 | 108.99 | +39.9 | 35.03 | 8.93e-19 * | 1.46e-03 * |

**Latencia p95 (ms)** — Kruskal-Wallis: estadístico = 78.65, p = 9.12e-14 → hay diferencias entre escenarios.

| Escenario vs base | Media | Base | Δ % | g Hedges | p Welch (Holm) | p Mann-Whitney (Holm) |
|---|---|---|---|---|---|---|
| individual-B | 549.45 | 729.81 | -24.7 | -7.21 | 1.10e-11 * | 1.24e-03 * |
| individual-C | 497.44 | 729.81 | -31.8 | -12.26 | 1.06e-14 * | 1.24e-03 * |
| raid0 | 540.44 | 729.81 | -25.9 | -11.24 | 4.80e-12 * | 1.24e-03 * |
| raid0-usb | 514.64 | 729.81 | -29.5 | -10.46 | 2.24e-14 * | 1.24e-03 * |
| raid1 | 561.20 | 729.81 | -23.1 | -6.69 | 1.98e-11 * | 1.24e-03 * |
| raid1-degradado | 534.77 | 729.81 | -26.7 | -10.48 | 1.42e-13 * | 1.24e-03 * |
| raid5 | 230.58 | 729.81 | -68.4 | -24.85 | 1.20e-20 * | 1.24e-03 * |
| raid5-degradado | 307.44 | 729.81 | -57.9 | -26.89 | 9.48e-14 * | 1.24e-03 * |

**Pares (IOPS)** — Welch con Holm dentro de la carga; IC 95 % de Δ en % de la referencia.

| Escenario | Referencia | Δ % | IC 95 % de Δ | g Hedges | p Welch (Holm) |
|---|---|---|---|---|---|
| raid0-usb | raid0 | +1.2 | [-0.3, +2.7] | 0.71 | 2.30e-01 |
| raid1 | individual-A | +118.3 | [+116.0, +120.6] | 49.43 | 3.12e-16 * |
| raid1-degradado | raid1 | -20.9 | [-22.0, -19.7] | -17.27 | 4.56e-15 * |
| raid1-degradado | individual-B | +0.2 | [-2.5, +2.9] | 0.06 | 8.86e-01 |
| raid5 | individual-B | +61.4 | [+58.4, +64.4] | 18.49 | 4.06e-17 * |
| raid5-degradado | raid5 | -49.7 | [-50.9, -48.6] | -40.69 | 2.89e-16 * |
| raid5 | raid0 | +34.0 | [+32.3, +35.6] | 18.57 | 2.89e-16 * |

## seq-escritura

**MiB/s** — Kruskal-Wallis: estadístico = 85.02, p = 4.75e-15 → hay diferencias entre escenarios.

| Escenario vs base | Media | Base | Δ % | g Hedges | p Welch (Holm) | p Mann-Whitney (Holm) |
|---|---|---|---|---|---|---|
| individual-B | 97.74 | 62.43 | +56.5 | 23.45 | 2.24e-12 * | 1.45e-03 * |
| individual-C | 50.56 | 62.43 | -19.0 | -183.78 | 6.29e-27 * | 1.45e-03 * |
| raid0 | 124.87 | 62.43 | +100.0 | 203.07 | 1.53e-20 * | 1.45e-03 * |
| raid0-usb | 102.26 | 62.43 | +63.8 | 173.26 | 3.37e-20 * | 1.45e-03 * |
| raid1 | 62.24 | 62.43 | -0.3 | -2.44 | 1.19e-04 * | 1.45e-03 * |
| raid1-degradado | 100.29 | 62.43 | +60.6 | 33.24 | 1.45e-13 * | 1.45e-03 * |
| raid5 | 102.77 | 62.43 | +64.6 | 78.83 | 6.96e-17 * | 1.45e-03 * |
| raid5-degradado | 102.30 | 62.43 | +63.9 | 119.67 | 1.50e-18 * | 1.45e-03 * |

**Latencia p95 (ms)** — Kruskal-Wallis: estadístico = 82.78, p = 1.34e-14 → hay diferencias entre escenarios.

| Escenario vs base | Media | Base | Δ % | g Hedges | p Welch (Holm) | p Mann-Whitney (Holm) |
|---|---|---|---|---|---|---|
| individual-B | 206.78 | 326.74 | -36.7 | -9.48 | 7.27e-10 * | 9.50e-04 * |
| individual-C | 400.14 | 326.74 | +22.5 | 19.50 | 1.30e-12 * | 6.06e-04 * |
| raid0 | 148.06 | 326.74 | -54.7 | -33.24 | 3.80e-23 * | 9.50e-04 * |
| raid0-usb | 173.64 | 326.74 | -46.9 | -32.04 | 1.33e-22 * | 9.50e-04 * |
| raid1 | 327.16 | 326.74 | +0.1 | 0.04 | 9.19e-01 | 6.97e-01 |
| raid1-degradado | 189.79 | 326.74 | -41.9 | -10.08 | 7.27e-10 * | 9.50e-04 * |
| raid5 | 192.73 | 326.74 | -41.0 | -28.00 | 1.15e-21 * | 9.50e-04 * |
| raid5-degradado | 198.81 | 326.74 | -39.2 | -24.58 | 3.95e-21 * | 9.50e-04 * |

**Pares (MiB/s)** — Welch con Holm dentro de la carga; IC 95 % de Δ en % de la referencia.

| Escenario | Referencia | Δ % | IC 95 % de Δ | g Hedges | p Welch (Holm) |
|---|---|---|---|---|---|
| raid0-usb | raid0 | -18.1 | [-18.4, -17.8] | -59.20 | 4.65e-26 * |
| raid1 | individual-A | -0.3 | [-0.4, -0.2] | -2.44 | 3.57e-04 * |
| raid1-degradado | raid1 | +61.1 | [+59.4, +62.9] | 33.35 | 1.96e-13 * |
| raid1-degradado | individual-B | +2.6 | [+0.9, +4.4] | 1.35 | 1.16e-02 * |
| raid5 | individual-B | +5.2 | [+3.6, +6.7] | 3.17 | 5.33e-05 * |
| raid5-degradado | raid5 | -0.5 | [-1.0, +0.1] | -0.77 | 9.04e-02 |
| raid5 | raid0 | -17.7 | [-18.1, -17.3] | -37.09 | 1.42e-20 * |

## seq-lectura

**MiB/s** — Kruskal-Wallis: estadístico = 77.63, p = 1.47e-13 → hay diferencias entre escenarios.

| Escenario vs base | Media | Base | Δ % | g Hedges | p Welch (Holm) | p Mann-Whitney (Holm) |
|---|---|---|---|---|---|---|
| individual-B | 101.42 | 62.18 | +63.1 | 20.38 | 7.75e-12 * | 1.37e-03 * |
| individual-C | 51.52 | 62.18 | -17.2 | -50.49 | 1.15e-18 * | 1.37e-03 * |
| raid0 | 122.95 | 62.18 | +97.7 | 131.40 | 3.48e-25 * | 1.37e-03 * |
| raid0-usb | 102.59 | 62.18 | +65.0 | 40.28 | 5.24e-15 * | 1.37e-03 * |
| raid1 | 69.69 | 62.18 | +12.1 | 8.11 | 4.49e-09 * | 1.37e-03 * |
| raid1-degradado | 101.17 | 62.18 | +62.7 | 14.07 | 1.85e-10 * | 1.37e-03 * |
| raid5 | 102.70 | 62.18 | +65.2 | 32.18 | 7.71e-14 * | 1.37e-03 * |
| raid5-degradado | 102.61 | 62.18 | +65.0 | 70.59 | 1.06e-19 * | 1.37e-03 * |

**Latencia p95 (ms)** — Kruskal-Wallis: estadístico = 82.40, p = 1.60e-14 → hay diferencias entre escenarios.

| Escenario vs base | Media | Base | Δ % | g Hedges | p Welch (Holm) | p Mann-Whitney (Holm) |
|---|---|---|---|---|---|---|
| individual-B | 173.43 | 291.08 | -40.4 | -10.73 | 5.52e-12 * | 8.67e-04 * |
| individual-C | 335.12 | 291.08 | +15.1 | 7.88 | 9.80e-11 * | 8.67e-04 * |
| raid0 | 153.09 | 291.08 | -47.4 | -25.25 | 4.17e-16 * | 8.67e-04 * |
| raid0-usb | 165.88 | 291.08 | -43.0 | -23.56 | 1.04e-14 * | 8.67e-04 * |
| raid1 | 274.83 | 291.08 | -5.6 | -2.37 | 2.92e-05 * | 8.67e-04 * |
| raid1-degradado | 171.76 | 291.08 | -41.0 | -12.97 | 2.89e-14 * | 8.67e-04 * |
| raid5 | 185.60 | 291.08 | -36.2 | -21.36 | 7.90e-12 * | 4.78e-04 * |
| raid5-degradado | 167.56 | 291.08 | -42.4 | -24.43 | 4.67e-13 * | 8.67e-04 * |

**Pares (MiB/s)** — Welch con Holm dentro de la carga; IC 95 % de Δ en % de la referencia.

| Escenario | Referencia | Δ % | IC 95 % de Δ | g Hedges | p Welch (Holm) |
|---|---|---|---|---|---|
| raid0-usb | raid0 | -16.6 | [-17.4, -15.8] | -19.04 | 5.51e-14 * |
| raid1 | individual-A | +12.1 | [+10.6, +13.5] | 8.11 | 1.79e-08 * |
| raid1-degradado | raid1 | +45.2 | [+41.2, +49.1] | 10.83 | 2.50e-10 * |
| raid1-degradado | individual-B | -0.2 | [-3.3, +2.8] | -0.07 | 1.00e+00 |
| raid5 | individual-B | +1.3 | [-0.8, +3.3] | 0.56 | 6.32e-01 |
| raid5-degradado | raid5 | -0.1 | [-1.3, +1.1] | -0.07 | 1.00e+00 |
| raid5 | raid0 | -16.5 | [-17.5, -15.5] | -15.43 | 5.29e-12 * |

## Fallos controlados

```
arreglo  segundos_reconstruccion  integridad_degradado  integridad_reconstruido
  raid1                      664                  True                     True
  raid5                      847                  True                     True
```
