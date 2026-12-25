#!/usr/bin/env python3
"""Doplňkové počty ke kapitolám 5, 6 a 7: kombinace řešení v první etapě a hodnocení ukázkové kazuistiky.

Vstup:  data/processed/k1_rez_ids.csv (kódy první etapy, bez textů),
        data/processed/kap7_hodnoceni_pseudo.csv (hodnocení Studie 3 s opravenými štítky, pseudonymy).
Výstup: vystupy/tabulky/kap57_doplnky_cisla.csv

Štítky se čistí stejně jako v notebooku 10_korpus.qmd (sjednocení velikosti písmen a překlepů,
vyřazení zástupných hodnot a kategorií mimo finální schéma). Ukázková kazuistika = Id 230 Studie 3
(exp229, zveřejněná na platformě Edustories i v datové sadě Edustories-en).

Spuštění: ./.venv/bin/python habilitace-2/analyzy/scripts/35_doplnky_cisla.py
"""
from __future__ import annotations

import hashlib
import re
from datetime import date
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[2]
K1 = ROOT / "data" / "processed" / "k1_rez_ids.csv"
HOD = ROOT / "data" / "processed" / "kap7_hodnoceni_pseudo.csv"
OUT = ROOT / "vystupy" / "tabulky" / "kap57_doplnky_cisla.csv"
SKRIPT = "analyzy/scripts/35_doplnky_cisla.py"
VYRAZENO = {"-", "?", "(zvolit)", "proaktivní řešení", "humor", "diagnóza", ""}
PREKLEPY = {"spolupráce s odbonríky": "spolupráce s odborníky"}
UKAZKA = 230


def kategorie(bunka) -> set[str]:
    if pd.isna(bunka):
        return set()
    s = {x.strip().lower() for x in re.split(r"[;,]", str(bunka))}
    return {PREKLEPY.get(x, x) for x in s} - VYRAZENO


def main() -> None:
    k = pd.read_csv(K1, dtype=str)
    res = k["solutions_annotated"].map(kategorie)
    chov = k["problems_annotated"].map(kategorie)
    s_udajem = res.map(len) > 0
    roz = res.map(lambda s: "rozhovor" in s)
    jen = res.map(lambda s: s == {"rozhovor"})
    postih = res.map(lambda s: bool(s & {"upozornění", "důsledky", "(kázeňské) tresty"}))
    m = {
        "reseni_n_s_udajem": int(s_udajem.sum()),
        "reseni_n_jediny_typ": int((res.map(len) == 1).sum()),
        "reseni_podil_jediny_typ": round((res.map(len) == 1).sum() / s_udajem.sum(), 4),
        "reseni_n_tresty": int(res.map(lambda s: "(kázeňské) tresty" in s).sum()),
        # napomenutí a postihy dohromady: kódovací strom řadí poznámku, důtku a sníženou známku z chování mezi důsledky
        "reseni_n_napomenuti_postihy": int(postih.sum()),
        "reseni_podil_napomenuti_postihy": round(postih.sum() / len(k), 4),
        "rozhovor_n": int(roz.sum()),
        "rozhovor_n_jediny": int(jen.sum()),
        "rozhovor_podil_jediny": round(jen.sum() / roz.sum(), 4),
    }
    for nazev, klic in [("sikana", "šikana"), ("fyz_agrese", "fyzická agrese"), ("verb_agrese", "verbální agrese"),
                        ("verb_naruseni", "verbální narušování výuky"), ("nepozornost", "nevěnování se výuce/nepozornost při výuce"),
                        ("pravidla", "porušování třídních/školních pravidel")]:
        z = chov.map(lambda s: klic in s) & roz
        m[f"rozhovor_n_{nazev}"] = int(z.sum())
        m[f"rozhovor_podil_jediny_{nazev}"] = round((jen & z).sum() / z.sum(), 4)
    h = pd.read_csv(HOD)
    h = h[h["Id"] == UKAZKA]
    for dim, vzor in [("vhodnost", "vhodna"), ("reaktivni", "reaktivni")]:
        for zdroj, kod in [("AI", 0), ("ucitel", 1)]:
            x = h[h["Otazka"].str.contains(vzor) & (h["Reseni_gen_AI"] == kod)]["Hodnoceni"].dropna()
            m[f"ukazka_{dim}_{zdroj}"] = round(x.mean(), 4)
            m[f"ukazka_n_{dim}_{zdroj}"] = len(x)
    sha = hashlib.sha256(K1.read_bytes() + HOD.read_bytes()).hexdigest()
    with OUT.open("w", encoding="utf-8", newline="") as fh:
        fh.write("metric,value,skript,data_sha,seed,datum\n")
        for a, b in m.items():
            fh.write(f"{a},{b},{SKRIPT},{sha},,{date.today().isoformat()}\n")
    print("\n".join(f"{a} = {b}" for a, b in m.items()))


if __name__ == "__main__":
    main()
