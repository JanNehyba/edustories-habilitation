#!/usr/bin/env python3
"""Proč má veřejná datová sada Edustories-en víc záznamů než kazuistik (oddíl 3.3).

Vstup (jen čtení): data/externi/hf-edustories-en/data/train-00000-of-00001.parquet (stažená kopie sady z Hugging Face).
Výstup: vystupy/tabulky/kap3_sada_cisla.csv, jen počty. Spuštění z kořene: .venv/Scripts/python.exe habilitace-2/analyzy/scripts/46_verejna_sada.py
"""
import re
import unicodedata
from pathlib import Path

import pandas as pd

R = Path(__file__).resolve().parents[2]
d = pd.read_parquet(R / "data/externi/hf-edustories-en/data/train-00000-of-00001.parquet")
fp = d["description_cs"].map(lambda x: re.sub(r"[^0-9a-zá-ž]", "", unicodedata.normalize("NFC", str(x)).lower()))
m = {"n_zaznamu": len(d), "n_id": d["id"].nunique(), "n_ruznych_popisu": fp.nunique(), "n_anotatorek": d["annotator_id"].nunique(),
     "n_id_vice_anotatorek": int((d.groupby("id")["annotator_id"].nunique() > 1).sum())}
(R / "vystupy/tabulky/kap3_sada_cisla.csv").write_text("metric,value\n" + "".join(f"{a},{b}\n" for a, b in m.items()), encoding="utf-8")
print(m)
