"""Procesa las salidas JSON de fio y produce tablas, pruebas estadísticas y figuras.

Uso: python3 analisis/analizar.py [carpeta_datos]   (por defecto ./datos)
Salidas: datos/resultados.csv, datos/resumen.csv, datos/estadistica.md, figuras/*.png
"""
import json
import sys
from itertools import combinations
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

DATOS = Path(sys.argv[1] if len(sys.argv) > 1 else "datos")
FIG = DATOS.parent / "figuras"
FIG.mkdir(exist_ok=True)
BASE = "individual-A"  # línea base: el disco que participa en todos los arreglos
ORDEN = ["individual-A", "individual-B", "individual-C", "raid0", "raid0-usb",
         "raid1", "raid1-degradado", "raid5", "raid5-degradado"]
METRICAS = {"mib_s": "MiB/s", "iops": "IOPS", "lat_p95_ms": "Latencia p95 (ms)", "cpu_pct": "CPU (%)"}
ALFA = 0.05


def leer():
    filas = []
    for f in sorted((DATOS / "fio").glob("*/*_rep*.json")):
        carga, rep = f.stem.rsplit("_rep", 1)
        job = json.loads(f.read_text())["jobs"][0]
        d = job["read"] if job["read"]["io_bytes"] else job["write"]
        filas.append(dict(escenario=f.parent.name, carga=carga, rep=int(rep),
                          mib_s=d["bw"] / 1024, iops=d["iops"],
                          lat_p95_ms=d["clat_ns"]["percentile"]["95.000000"] / 1e6,
                          cpu_pct=job["usr_cpu"] + job["sys_cpu"]))
    return pd.DataFrame(filas)


def ic95(x):
    x = np.asarray(x)
    if len(x) < 2:
        return np.nan
    return stats.t.ppf(0.975, len(x) - 1) * x.std(ddof=1) / np.sqrt(len(x))


def hedges_g(a, b):
    na, nb = len(a), len(b)
    sp = np.sqrt(((na - 1) * np.var(a, ddof=1) + (nb - 1) * np.var(b, ddof=1)) / (na + nb - 2))
    if sp == 0:
        return np.nan
    return (np.mean(a) - np.mean(b)) / sp * (1 - 3 / (4 * (na + nb) - 9))


def holm(p):
    p = np.asarray(p, float)
    orden = np.argsort(p)
    ajust = np.empty_like(p)
    acumulado = 0
    for i, k in enumerate(orden):
        acumulado = max(acumulado, min(1, (len(p) - i) * p[k]))
        ajust[k] = acumulado
    return ajust


def resumen(df):
    g = df.groupby(["carga", "escenario"])
    out = []
    for (carga, esc), s in g:
        fila = dict(carga=carga, escenario=esc, n=len(s))
        for m in METRICAS:
            fila[f"{m}_media"] = s[m].mean()
            fila[f"{m}_mediana"] = s[m].median()
            fila[f"{m}_de"] = s[m].std(ddof=1)
            fila[f"{m}_min"] = s[m].min()
            fila[f"{m}_max"] = s[m].max()
            fila[f"{m}_ic95"] = ic95(s[m])
        out.append(fila)
    r = pd.DataFrame(out)
    base = r[r.escenario == BASE].set_index("carga")
    for m in ["mib_s", "iops"]:  # mayor es mejor
        r[f"{m}_vs_base_pct"] = r.apply(lambda f: (f[f"{m}_media"] / base.loc[f.carga, f"{m}_media"] - 1) * 100
                                        if f.carga in base.index else np.nan, axis=1)
    r["lat_vs_base_pct"] = r.apply(lambda f: (1 - f.lat_p95_ms_media / base.loc[f.carga, "lat_p95_ms_media"]) * 100
                                   if f.carga in base.index else np.nan, axis=1)  # reducción de latencia
    return r


def pruebas(df):
    lineas = ["# Análisis estadístico", "",
              f"Nivel de significancia α = {ALFA}. Línea base: `{BASE}`. "
              "Normalidad: Shapiro-Wilk. Global: ANOVA de una vía (si todos los grupos son normales) "
              "o Kruskal-Wallis. Contra la línea base: Welch t y Mann-Whitney U, con corrección de Holm; "
              "tamaño del efecto: g de Hedges.", ""]
    for carga in sorted(df.carga.unique()):
        d = df[df.carga == carga]
        escs = [e for e in ORDEN if e in d.escenario.unique()]
        lineas += [f"## {carga}", ""]
        principal = "iops" if carga.startswith("rand") else "mib_s"  # métrica natural de cada carga
        for m in [principal, "lat_p95_ms"]:
            grupos = [d[d.escenario == e][m].values for e in escs]
            normales = all(len(x) >= 3 and (np.ptp(x) == 0 or stats.shapiro(x).pvalue > ALFA) for x in grupos)
            if normales:
                est, p = stats.f_oneway(*grupos); prueba = "ANOVA"
            else:
                est, p = stats.kruskal(*grupos); prueba = "Kruskal-Wallis"
            lineas.append(f"**{METRICAS[m]}** — {prueba}: estadístico = {est:.2f}, p = {p:.2e} "
                          f"→ {'hay' if p < ALFA else 'no hay'} diferencias entre escenarios.")
            lineas.append("")
            base = d[d.escenario == BASE][m].values
            comp = [e for e in escs if e != BASE]
            pw = [stats.ttest_ind(d[d.escenario == e][m].values, base, equal_var=False).pvalue for e in comp]
            pu = [stats.mannwhitneyu(d[d.escenario == e][m].values, base).pvalue for e in comp]
            pw_h, pu_h = holm(pw), holm(pu)
            lineas += ["| Escenario vs base | Media | Base | Δ % | g Hedges | p Welch (Holm) | p Mann-Whitney (Holm) |",
                       "|---|---|---|---|---|---|---|"]
            for e, a, b in zip(comp, pw_h, pu_h):
                x = d[d.escenario == e][m].values
                lineas.append(f"| {e} | {x.mean():.2f} | {base.mean():.2f} | "
                              f"{(x.mean() / base.mean() - 1) * 100:+.1f} | {hedges_g(x, base):.2f} | "
                              f"{a:.2e}{' *' if a < ALFA else ''} | {b:.2e}{' *' if b < ALFA else ''} |")
            lineas.append("")
        # Comparaciones entre arreglos (no contra la base), Holm dentro de cada carga
        pares = [(x, y) for x, y in PARES if {x, y} <= set(escs)]
        if pares:
            filas = []
            for x, y in pares:
                a, b = d[d.escenario == x][principal].values, d[d.escenario == y][principal].values
                bajo, alto = ic95_dif(a, b)
                filas.append((x, y, (a.mean() / b.mean() - 1) * 100, bajo / b.mean() * 100, alto / b.mean() * 100,
                              hedges_g(a, b), stats.ttest_ind(a, b, equal_var=False).pvalue))
            lineas += [f"**Pares ({METRICAS[principal]})** — Welch con Holm dentro de la carga; IC 95 % de Δ en % de la referencia.", "",
                       "| Escenario | Referencia | Δ % | IC 95 % de Δ | g Hedges | p Welch (Holm) |", "|---|---|---|---|---|---|"]
            for (x, y, dp, lo, hi, g, _), ph in zip(filas, holm([f[-1] for f in filas])):
                lineas.append(f"| {x} | {y} | {dp:+.1f} | [{lo:+.1f}, {hi:+.1f}] | {g:.2f} | {ph:.2e}{' *' if ph < ALFA else ''} |")
            lineas.append("")
    return "\n".join(lineas)


# Pares de interés: efecto USB, efecto de la degradación y arreglo frente a su miembro equivalente
PARES = [("raid0-usb", "raid0"), ("raid1", "individual-A"), ("raid1-degradado", "raid1"),
         ("raid1-degradado", "individual-B"), ("raid5", "individual-B"), ("raid5-degradado", "raid5"),
         ("raid5", "raid0")]


def ic95_dif(a, b):
    """IC 95 % de mean(a) - mean(b) con grados de libertad de Welch-Satterthwaite."""
    va, vb = np.var(a, ddof=1) / len(a), np.var(b, ddof=1) / len(b)
    se = np.sqrt(va + vb)
    gl = (va + vb) ** 2 / (va ** 2 / (len(a) - 1) + vb ** 2 / (len(b) - 1)) if se > 0 else 1
    m = np.mean(a) - np.mean(b)
    return m - stats.t.ppf(0.975, gl) * se, m + stats.t.ppf(0.975, gl) * se


def figuras(r):
    for m, etiqueta in METRICAS.items():
        cargas = sorted(r.carga.unique())
        fig, ejes = plt.subplots(1, len(cargas), figsize=(4 * len(cargas), 4), sharey=False)
        for ax, c in zip(np.atleast_1d(ejes), cargas):
            s = r[r.carga == c].set_index("escenario").reindex([e for e in ORDEN if e in set(r[r.carga == c].escenario)])
            ax.bar(range(len(s)), s[f"{m}_media"], yerr=s[f"{m}_ic95"], capsize=3, color="#4C78A8")
            ax.set_xticks(range(len(s)), s.index, rotation=60, ha="right", fontsize=8)
            ax.set_title(c); ax.set_ylabel(etiqueta)
        fig.suptitle(f"{etiqueta} por escenario (media ± IC 95 %)")
        fig.tight_layout(); fig.savefig(FIG / f"{m}.png", dpi=150); plt.close(fig)


def fallos():
    filas = []
    for d in sorted((DATOS / "fallo").glob("*")):
        f = d / "reconstruccion.csv"
        ok = lambda n: (d / n).exists() and "FAILED" not in (d / n).read_text() and (d / n).read_text().strip() != ""
        filas.append(dict(arreglo=d.name,
                          segundos_reconstruccion=int(f.read_text().split(",")[1]) if f.exists() else None,
                          integridad_degradado=ok("sha256_degradado.txt"),
                          integridad_reconstruido=ok("sha256_reconstruido.txt")))
    return pd.DataFrame(filas)


if __name__ == "__main__":
    df = leer()
    assert not df.empty, f"No hay JSON de fio en {DATOS / 'fio'}"
    df.to_csv(DATOS / "resultados.csv", index=False)
    r = resumen(df)
    r.to_csv(DATOS / "resumen.csv", index=False)
    texto = pruebas(df)
    fa = fallos()
    if not fa.empty:
        texto += "\n## Fallos controlados\n\n```\n" + fa.to_string(index=False) + "\n```\n"
    (DATOS / "estadistica.md").write_text(texto, encoding="utf-8")
    figuras(r)
    print(r[["carga", "escenario", "n", "mib_s_media", "mib_s_ic95", "iops_media", "lat_p95_ms_media"]]
          .round(2).to_string(index=False))
