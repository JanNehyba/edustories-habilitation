#!/usr/bin/env python3
"""Pozná jazykový model aspoň to, zda řešení uspělo? Oba druhy úspěchu sloučené do jednoho (oddíl 8.6).

Vstup: data/processed/k3_predikce_raw.csv (uložené předpovědi, žádný nový běh). Výstup: vystupy/tabulky/kap8_uspech_neuspech_cisla.csv.
Stejná množina jako v tabulce 8.4: hodnoticí kazuistiky, na jejichž dopadu se obě anotátorky shodly, bez příkladů v instrukci.
Neplatná odpověď se počítá jako chybná. Spuštění z kořene repozitáře: python analyzy/scripts/48_uspech_neuspech.py
"""
from pathlib import Path

import pandas as pd

R = Path(__file__).resolve().parents[2]
SKRIPT = "analyzy/scripts/48_uspech_neuspech.py"
p = pd.read_csv(R / "data/processed/k3_predikce_raw.csv", dtype=str)
m = {}
for model in ("kimi-k3", "glm-5.3"):
    d = p[(p.model == model) & (p.mnozina == "eval") & (p.varianta == "zero_shot") & (p.dopad_A12 == p.dopad_A2)]
    j = model.replace("-", "_").replace(".", "_"); ne = d.dopad_A12.eq("NEU"); platna = d.predikce.isin(["NEU", "KU", "DU"]); h = d.predikce.eq("NEU")
    m[f"n_{j}"] = len(d)
    m[f"poznane_neuspechy_{j}"] = round((h & ne).sum() / ne.sum(), 4)
    m[f"poznane_uspechy_{j}"] = round((~h & platna & ~ne).sum() / (~ne).sum(), 4)
    m[f"presnost_{j}"] = round((h.eq(ne) & platna).mean(), 4)
    m[f"dlouhodoby_urceny_jako_kratkodoby_{j}"] = round(d[d.dopad_A12.eq("DU")].predikce.eq("KU").mean(), 4)
    m[f"predpovezene_neuspechy_{j}"] = int(h.sum()); m[f"potvrzene_neuspechy_{j}"] = int((h & ne).sum())
    m["tipovani_uspechu"] = round((~ne).mean(), 4)
(R / "vystupy/tabulky/kap8_uspech_neuspech_cisla.csv").write_text("metric,value,skript\n" + "".join(f"{a},{b},{SKRIPT}\n" for a, b in m.items()), encoding="utf-8")
print("\n".join(f"{a} = {b}" for a, b in m.items()))
