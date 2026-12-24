"""Obrázek 2.1: prostor řešení a přibližné místo čtyř rámců (kapitola 2).

Vstup: vystupy/tabulky/kap2_polohy_ramcu.csv: 27 postupů, z nichž se rámce podle odborných popisů skládají,
ohodnocených na škálách −2 až +2 z manuálu druhé etapy (příloha A.2). Hodnotil je čtyřikrát jazykový model Claude,
postupy viděl bez názvu rámce. Rámec leží v průměru svých postupů. Je to výklad, ne měření.
Výstup: vystupy/obrazky/kap2_prostor.png a .pdf. Prostorový výpočet (sledování paprsků), popisky jsou vektorové.
Spuštění: python analyzy/scripts/fig_02_prostor.py
"""
import csv
from collections import defaultdict
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.patheffects as pe
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.transforms import Bbox

KOREN = Path(__file__).resolve().parents[2]
plt.rcParams.update({"font.family": ["Arial", "DejaVu Sans"], "pdf.fonttype": 42})
MODRA, ORANZOVA = np.array([0, 0, 220]) / 255, np.array([255, 115, 0]) / 255   # MU a PdF, viz GRAFICKY-MANUAL.md
OSY = ("reaktivni_proaktivni", "humanisticka_behavioralni", "systemova_situacni")
SIRKA, VYSKA, PALCU = 1740, 1180, 5.79   # obrazové body a šířka v sazbě
S, V, Z, R = 1.5, 1.15, 1.2, 0.105       # roztažení os a poloměr kuličky


def polohy():
    hodnoty = defaultdict(list)
    with open(KOREN / "vystupy/tabulky/kap2_polohy_ramcu.csv", encoding="utf-8-sig", newline="") as f:
        for r in csv.DictReader(f):
            hodnoty[r["ramec"]].append([np.mean([int(r[f"{o}_{k}"]) for k in range(1, 5)]) for o in OSY])
    # x humanistická–behaviorální (.93: kulička na krajním pólu zůstane celá nad plochou), y reaktivní–proaktivní, z situační–systémová
    return {k: (b / 2 * .93 * S, a / 2 * V, -c / 2 * Z) for k, (a, b, c) in ((k, np.mean(v, 0)) for k, v in hodnoty.items())}


class Kamera:
    def __init__(s, oko, cil, ohnisko):
        s.o = np.array(oko, float); f = np.array(cil, float) - s.o; s.f = f / np.linalg.norm(f)
        s.r = np.cross([0, 1., 0], s.f); s.r /= np.linalg.norm(s.r); s.u = np.cross(s.f, s.r); s.k = ohnisko

    def paprsky(s, ss):
        X, Y = np.meshgrid((np.arange(SIRKA * ss) + .5) / ss, (np.arange(VYSKA * ss) + .5) / ss)
        d = s.f + ((X - SIRKA / 2) / (VYSKA / 2) / s.k)[..., None] * s.r - ((Y - VYSKA / 2) / (VYSKA / 2) / s.k)[..., None] * s.u
        return d / np.linalg.norm(d, axis=-1, keepdims=True)

    def bod(s, p):
        v = np.array(p, float) - s.o; t = v @ s.f
        return np.array([SIRKA / 2 + (v @ s.r) / t * s.k * VYSKA / 2, VYSKA / 2 - (v @ s.u) / t * s.k * VYSKA / 2])


def hladky(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def kresli(kam, koule, tyce, meze, znacky, ss=2):
    D, O = kam.paprsky(ss), kam.o; T = np.full(D.shape[:2], 1e9); C = np.ones(D.shape)
    L = np.array([-.35, .80, -.75]); L /= np.linalg.norm(L)
    for a, b, r, barva in tyce:
        a, b = np.array(a, float), np.array(b, float); ba, oa = b - a, O - a; bb = ba @ ba; bd = D @ ba; bo = ba @ oa; do = D @ oa
        A = bb - bd ** 2; B = bb * do - bo * bd; h = B * B - A * (bb * (oa @ oa) - bo ** 2 - r * r * bb); ok = h > 0
        t = np.where(ok, (-B - np.sqrt(np.where(ok, h, 0))) / np.where(np.abs(A) < 1e-9, 1e-9, A), 1e9); y = bo + t * bd
        m = ok & (y > 0) & (y < bb) & (t > 0) & (t < T); P = O + D[m] * t[m][:, None]; N = (P - a - ba * (y[m] / bb)[:, None]) / r
        C[m] = np.clip(np.array(barva) * (.55 + .45 * np.clip(N @ L, 0, 1))[:, None] + .10, 0, 1); T[m] = t[m]
    for c, barva in koule:
        o = O - np.array(c); B = D @ o; h = B * B - (o @ o - R * R); m = h > 0; t = np.where(m, -B - np.sqrt(np.where(m, h, 0)), 1e9); m &= t < T
        N = (O + D[m] * t[m][:, None] - np.array(c)) / R; H = L - D[m]; H /= np.linalg.norm(H, axis=-1, keepdims=True)
        dif = np.clip(N @ L, 0, 1)[:, None]; hem = (.5 + .5 * N[:, 1])[:, None]; lesk = np.clip((N * H).sum(-1), 0, 1)[:, None] ** 42
        okraj = (1 - np.clip(-(N * D[m]).sum(-1), 0, 1))[:, None] ** 3
        C[m] = np.clip(barva * (.58 + .40 * dif + .10 * hem) + np.array([.34, .38, .60]) * (.5 * dif ** 1.3 + .12 * hem) + .55 * lesk + .10 * okraj, 0, 1); T[m] = t[m]
    # průhledná plocha uprostřed osy: co je pod ní, je vidět přes ni
    t = -O[1] / np.where(np.abs(D[..., 1]) < 1e-9, 1e-9, D[..., 1]); X, Y = O[0] + t * D[..., 0], O[2] + t * D[..., 2]
    m = (np.abs(X) <= meze[0]) & (np.abs(Y) <= meze[1]) & (t > 0) & (t < T); c = np.broadcast_to([.80, .85, .98], D.shape).copy(); px = np.maximum(t, .1) * .0011
    for q in (X, Y):
        w = (1 - hladky(.007, .007 + px * 1.5, np.abs(q)))[..., None]; c = c * (1 - w) + np.array([.62, .65, .78]) * w
    for q in znacky:
        w = (.55 * (1 - hladky(.78, 1.15, np.hypot(X - q[0], Y - q[2]) / (R * .62))))[..., None]; c = c * (1 - w) + np.array([.36, .40, .86]) * w
    C[m] = C[m] * .5 + c[m] * .5
    return C.reshape(VYSKA, ss, SIRKA, ss, 3).mean((1, 3))


def main():
    mista = polohy(); kam = Kamera((2.0, 3.7, -6.7), (-.12, .16, 0), 3.98); mx, mz = S * 1.07, Z * 1.17
    barva = lambda c: MODRA if c[1] > 0 else ORANZOVA
    rohy = [(-mx, 0, -mz), (mx, 0, -mz), (mx, 0, mz), (-mx, 0, mz)]
    tyce = [((c[0], 0, c[2]), (c[0], c[1] - np.sign(c[1]) * R * .9, c[2]), .014, barva(c) * .75) for c in mista.values()]
    tyce += [(rohy[i], rohy[(i + 1) % 4], .007, (.45, .48, .70)) for i in range(4)]
    obraz = kresli(kam, [(c, barva(c)) for c in mista.values()], tyce, (mx, mz), mista.values())
    fig = plt.figure(figsize=(PALCU, PALCU * VYSKA / SIRKA)); ax = fig.add_axes([0, 0, 1, 1])
    ax.imshow(obraz, extent=(0, SIRKA, VYSKA, 0), interpolation="lanczos"); ax.set_xlim(0, SIRKA); ax.set_ylim(VYSKA, 0); ax.axis("off")

    def text(p, t, dx=0, dy=0, ha="center", barva="black", tucne=False, vel=9.5):
        x, y = kam.bod(p); o = ax.text(x + dx, y + dy, t, ha=ha, va="center", fontsize=vel, color=barva, fontweight="bold" if tucne else "normal", linespacing=1.2, zorder=6)
        if tucne: o.set_path_effects([pe.withStroke(linewidth=3, foreground="white", alpha=.9)])

    def sipka(a, b, styl="<|-|>", barva="black", lw=1.1):
        ax.annotate("", xy=kam.bod(b), xytext=kam.bod(a), zorder=5, arrowprops=dict(arrowstyle=styl, lw=lw, color=barva, shrinkA=0, shrinkB=0, mutation_scale=9 if lw < 1.5 else 11))

    sipka((-mx, 0, -mz - .16), (mx, 0, -mz - .16)); text((-mx, 0, -mz - .16), "Humanistická", 120, 62); text((mx, 0, -mz - .16), "Behaviorální", -130, 36)
    sipka((mx + .14, 0, -mz), (mx + .14, 0, mz)); text((mx + .14, 0, -mz), "Situační", 18, 8, "left"); text((mx + .14, 0, mz), "Systémová", 16, 0, "left")
    x0 = -mx - .20; dole = -.62 * V
    sipka((x0, .03, -mz), (x0, V, -mz), "-|>", "#0000DC", 1.6); sipka((x0, -.03, -mz), (x0, dole, -mz), "-|>", "#E06000", 1.6)
    text((x0, V, -mz), "Proaktivní\n(nad plochou)", dy=-40); text((x0, dole, -mz), "Reaktivní\n(pod plochou)", dy=42)
    for n, c in mista.items():
        text(c, n, 50, 2 if c[1] > 0 else 6, "left", "#0000DC" if c[1] > 0 else "#B34700", True, 10)
    # prázdný okraj nahoře a dole pryč, šířka zůstává, aby písmo mělo v knize velikost, v jaké je zadané
    k = PALCU / SIRKA; rez = Bbox([[0, (VYSKA - 1062) * k], [PALCU, (VYSKA - 232) * k]])
    for pripona, dpi in ((".png", 300), (".pdf", 400)):
        fig.savefig(KOREN / f"vystupy/obrazky/kap2_prostor{pripona}", dpi=dpi, bbox_inches=rez)
    for n, c in mista.items(): print(f"{n:18s} x {c[0]:+.2f} y {c[1]:+.2f} z {c[2]:+.2f}")


if __name__ == "__main__":
    main()
