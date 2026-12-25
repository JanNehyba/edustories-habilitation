#!/usr/bin/env python3
"""Kdo situaci vyprávěl a které dvě kazuistiky patří k sobě: podklad pro srovnání v kapitole 5.

Vstup (jen čtení, neveřejný): tabulka korpusu z 22. 8. 2024 (S4) a data/processed/k1_rez_ids.csv.
Výstup: data/processed/k1_vypravec.csv, jeden řádek = kazuistika řezu Studie 1 (1 359), bez textů a bez odkazů:
  mat_id (klíč řádku v k1_rez_ids.csv, case_uid 13 kazuistikám chybí), dvojice (pořadové číslo, prázdné = kazuistika dvojici nemá),
  oznaceni (uspech / neuspech podle šablony),
  praxe_roky (délka praxe toho, kdo situaci vyprávěl, číslem; prázdné = neuvedeno), vek_zaka (číslem).
  vystupy/tabulky/kap5_vypravec_cisla.csv: jen počty a medián.

Dvojice = zvládnutá a nezvládnutá situace zapsané do téhož souboru (šablona má pro každou vlastní část). Řádky řezu se k tabulce
připojují stejně jako v 11_k1_rez.py, tedy otiskem prvních 120 znaků popisu. Údaj o praxi někdy obsahuje celý text, proto se čte jen
z polí do 100 znaků, u rozmezí platí střed, u dvou údajů (zvládnutá a nezvládnutá situace) ten, který ke kazuistice patří, a hodnoty
nad 50 let se vynechávají. Text pole se nikam nevypisuje.

Spuštění z kořene: .venv/Scripts/python.exe habilitace-2/analyzy/scripts/40_vypravec_data.py
"""
from __future__ import annotations

import csv
import re
import sys
import unicodedata
from pathlib import Path

import pandas as pd

csv.field_size_limit(10**9)
ROOT = Path(__file__).resolve().parents[2]
S4 = ROOT / "data/raw/korpus/matice/Poslední záloha databáze 4.9.2024/matrix-annotated-22-08-2024 (2).csv"
REZ = ROOT / "data/processed/k1_rez_ids.csv"
OUT = ROOT / "data/processed/k1_vypravec.csv"
CISLA = ROOT / "vystupy/tabulky/kap5_vypravec_cisla.csv"
SKRIPT = "analyzy/scripts/40_vypravec_data.py"


def fp(x):
    if pd.isna(x):
        return None
    s = unicodedata.normalize("NFC", str(x)).lower()
    return re.sub(r"[^0-9a-zá-ž]", "", s)[:120] or None


def cislo(x, horni):
    """První číslo z krátkého pole, u rozmezí (4–5) jeho střed."""
    x = "" if pd.isna(x) else str(x).strip()
    if not x or len(x) > 100:
        return None
    c = [float(q.replace(",", ".")) for q in re.findall(r"\d+(?:[.,]\d+)?", x)]
    if not c:
        return None
    v = sum(c[:2]) / 2 if re.search(r"\d\s*(?:-|–|až)\s*\d", x) and len(c) >= 2 else c[0]
    return v if 0 <= v <= horni else None


def praxe(x, oznaceni):
    """Délka praxe vypravěče. Některé soubory uvádějí dvě čísla, zvlášť pro zvládnutou (++) a nezvládnutou (--) situaci."""
    s = "" if pd.isna(x) else str(x).strip()
    if s and len(s) <= 100:
        plus = re.search(r"(\d+)[^\d+]*\([^)]*\+\+", s) or re.search(r"\+\+\)?\s*(\d+)", s)
        minus = re.search(r"(\d+)[^\d]*\([^)]*--", s) or re.search(r"(?:--|–)\)?\s*(\d+)", s) if "++" in s else None
        dve = re.fullmatch(r"(?:1\.\s*)?(\d+)(?: let)?\s*(?:/|a)\s*(?:2\.\s*)?(\d+)(?: let)?", s)
        if dve and abs(int(dve[1]) - int(dve[2])) > 1:
            plus, minus = dve[1], dve[2]
        elif plus and minus:
            plus, minus = plus[1], minus[1]
        else:
            plus = minus = None
        if plus and minus and oznaceni in ("uspech", "neuspech"):
            return float(plus if oznaceni == "uspech" else minus)
    return cislo(x, 50)


def main() -> None:
    m = pd.read_csv(S4, encoding="utf-8-sig", dtype=str, engine="python")
    m["fp"] = m["description_cs"].map(fp)
    m = m[m["problems_annotated"].notna() & (m["problems_annotated"].str.strip() != "") & ~m.duplicated("fp")]
    r = m.merge(pd.read_csv(REZ, dtype=str)[["fp", "mat_id"]], on="fp", validate="one_to_one")
    r["oznaceni"] = r["outcome"].str.strip().map({"/++": "uspech", "/--": "neuspech"})
    r["praxe_roky"] = [praxe(x, o) for x, o in zip(r["practice_years"], r["oznaceni"])]
    r["vek_zaka"] = r["age"].map(lambda x: cislo(x, 26))
    g = r.groupby("link")["oznaceni"].agg(lambda s: sorted(s.dropna()) == ["neuspech", "uspech"] and s.notna().all())
    par = r[r["link"].isin(g[g].index)].groupby("link")["mat_id"].min().map(int).sort_values()
    cis = {link: i for i, link in enumerate(par.index, 1)}
    r["dvojice"] = r["link"].map(cis).astype("Int64")
    out = r[["mat_id", "dvojice", "oznaceni", "praxe_roky", "vek_zaka"]].sort_values("mat_id", key=lambda s: s.map(int))
    out.to_csv(OUT, index=False, encoding="utf-8")
    p, v = r["praxe_roky"].dropna(), r["vek_zaka"].dropna()
    d = r[r["dvojice"].notna()].pivot(index="dvojice", columns="oznaceni", values="praxe_roky").dropna()
    c = {"n_rez": len(r), "n_praxe": len(p), "praxe_median": p.median(), "praxe_q1": p.quantile(.25), "praxe_q3": p.quantile(.75),
         "praxe_podil_pod_3": round((p < 3).mean(), 4), "praxe_podil_nad_20": round((p > 20).mean(), 4), "n_dvojic": len(cis),
         "n_dvojic_s_praxi_u_obou": len(d), "n_dvojic_praxe_se_lisi": int((d["uspech"] != d["neuspech"]).sum()),
         "n_vek": len(v), "vek_median": v.median()}
    CISLA.write_text("metric,value,skript\n" + "".join(f"{a},{b},{SKRIPT}\n" for a, b in c.items()), encoding="utf-8")
    print("\n".join(f"{a} = {b}" for a, b in c.items()))


if __name__ == "__main__":
    sys.exit(main())
