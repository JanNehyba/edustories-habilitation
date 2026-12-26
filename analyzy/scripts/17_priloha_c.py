#!/usr/bin/env python3
"""Počty kazuistik v tabulce C.1 (registr anotačních událostí).

Vstup:  data/processed/anotace_pokryti.csv (kolik kódů má která kazuistika v kterém kole)
Výstup: vystupy/tabulky/priloha_c_cisla.csv

Skript kontroluje, že počty kazuistik ve více kolech a etapách souhlasí s kap4_metodologie_cisla.csv,
a když je po ruce text přílohy, i to, že v něm stojí stejná čísla. Text přílohy nepřepisuje.

Spuštění: python analyzy/scripts/17_priloha_c.py
"""
from __future__ import annotations

import csv
import hashlib
import re
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "data" / "processed" / "anotace_pokryti.csv"
TAB = ROOT / "vystupy" / "tabulky"
KAPITOLA = ROOT / "kapitoly" / "cs" / "appendix-C-supplementary-tables.md"
OUT = TAB / "priloha_c_cisla.csv"
SKRIPT = "analyzy/scripts/17_priloha_c.py"

ETAPY = {
    "první": ["k1_test_03_24", "k1_test_04_24", "k1_naostro_05_24"],
    "druhá": ["k2_setkani10_04_25", "k2_anotace40_04_25", "k2_final351_06_25"],
    "třetí": ["k3_zacvik_26", "k3_pilot1_26", "k3_pilot2_26", "k3_final_26"],
}
KOLA = [kolo for kola in ETAPY.values() for kolo in kola]
# souhrnná tabulka lidských kódů první etapy (sloupec nese historický název) a zveřejněná datová sada
DALSI = ["llm_anotace_matice_08_24", "hf_publikovano_en"]


def main() -> None:
    with SRC.open(encoding="utf-8") as fh:
        radky = list(csv.DictReader(fh))
    ma = lambda r, sloupec: int(r.get(sloupec) or 0) > 0
    pocty = {s: sum(ma(r, s) for r in radky) for s in KOLA + DALSI}
    v_kolech = [sum(ma(r, k) for k in KOLA) for r in radky]
    v_etapach = [sum(any(ma(r, k) for k in kola) for kola in ETAPY.values()) for r in radky]

    with (TAB / "kap4_metodologie_cisla.csv").open(encoding="utf-8") as fh:
        kap4 = {r["metric"]: float(r["value"]) for r in csv.DictReader(fh)}
    ocekavano = {"multiplicita_2x": v_kolech.count(2), "multiplicita_3x": v_kolech.count(3), "multiplicita_4x": v_kolech.count(4),
                 "prekryv_ge2_udalosti": sum(n >= 2 for n in v_kolech),
                 "prekryv_ge2_kampane": sum(n >= 2 for n in v_etapach), "prekryv_ge3_kampane": sum(n >= 3 for n in v_etapach)}
    for klic, n in ocekavano.items():
        if kap4[klic] != n:
            raise SystemExit(f"{klic}: vychází {n}, kap4_metodologie_cisla.csv uvádí {kap4[klic]:.0f}")

    cisla = {f"c1_{s}": n for s, n in pocty.items()} | {"c2_multiplicita_1x": v_kolech.count(1)}
    sha = hashlib.sha256(SRC.read_bytes()).hexdigest()
    with OUT.open("w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh, lineterminator="\n")
        w.writerow(["metric", "value", "skript", "data_sha", "seed", "datum"])
        w.writerows([k, v, SKRIPT, sha, "", date.today().isoformat()] for k, v in cisla.items())
    print(f"{len(cisla)} počtů -> {OUT.relative_to(ROOT)}")

    if KAPITOLA.exists():
        v_textu = re.findall(r"([\d  ]+?)\s*<!-- manifest priloha_c_cisla: (\w+)=", KAPITOLA.read_text(encoding="utf-8"))
        for cislo, klic in v_textu:
            if int(re.sub(r"\D", "", cislo)) != cisla[klic]:
                raise SystemExit(f"{klic}: v příloze {cislo.strip()}, výpočet {cisla[klic]}")
        print(f"příloha C: {len(v_textu)} čísel souhlasí")


if __name__ == "__main__":
    main()
