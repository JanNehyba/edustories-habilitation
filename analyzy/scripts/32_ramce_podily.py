#!/usr/bin/env python3
"""Podíly hodnocení s aspoň jedním rozpoznaným rámcem podle zdroje řešení (Studie 3).

Doplňuje logistický model rámců z notebooku 30_ai_vs_ucitel.qmd o prosté podíly,
na nichž kniha v oddílu 7.2 vysvětluje, co je šance. Jednotkou je hodnocení jednoho
řešení jednou anotátorkou (stejná jednotka jako v logistickém modelu).
Základ zahrnuje i kombinace, v nichž anotátorka nevyplnila žádnou škálu; vedle toho skript
uvádí podíly jen mezi ohodnocenými řešeními (aspoň jedna vyplněná škála).

Vstup:  data/processed/kap7_hodnoceni_pseudo.csv (jen čtení; bez textů kazuistik)
Výstup: vystupy/tabulky/kap7_ramce_podily_cisla.csv

Kontrola: skript musí reprodukovat počet označení rámců a podíl označení u generovaných
řešení z manifestu kap7_k2_shoda_cisla (ramce_n_labelu_celkem, ramce_podil_labelu_AI).
Když nesedí, skončí chybou a nic nezapíše.

Spuštění: ./.venv/bin/python habilitace-2/analyzy/scripts/32_ramce_podily.py
"""
from __future__ import annotations

import csv
import hashlib
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "data" / "processed" / "kap7_hodnoceni_pseudo.csv"
TAB = ROOT / "vystupy" / "tabulky"
OUT = TAB / "kap7_ramce_podily_cisla.csv"
REF = TAB / "kap7_k2_shoda_cisla.csv"
SKRIPT = "analyzy/scripts/32_ramce_podily.py"
RAMCE = ("Pristup.I", "Pristup.II", "Pristup.III")
PRAZDNE = {"", "nic", "NA"}


def main() -> None:
    with SRC.open(encoding="utf-8", newline="") as fh:
        rows = list(csv.DictReader(fh))
    sha = hashlib.sha256(SRC.read_bytes()).hexdigest()

    # jedno hodnocení = (kazuistika, anotátorka, zdroj); rámce se v řádcích dimenzí opakují
    hodn: dict[tuple[str, str, str], set[tuple[str, ...]]] = {}
    ohodnoceno: set[tuple[str, str, str]] = set()  # aspoň jedna vyplněná škála
    for r in rows:
        klic = (r["Id"], r["anotator_name"], r["Reseni_gen_AI"])
        labely = tuple("" if r[c] in PRAZDNE else r[c] for c in RAMCE)
        hodn.setdefault(klic, set()).add(labely)
        if r["Hodnoceni"] not in PRAZDNE:
            ohodnoceno.add(klic)

    # notebook 30 počítá označení z unikátních řádků (Id, anotátorka, zdroj, tři pole rámců)
    n_label = {"0": 0, "1": 0}
    n_hodn = {"0": 0, "1": 0}
    n_s_ramcem = {"0": 0, "1": 0}
    n_ohodn = {"0": 0, "1": 0}
    n_ramec_bez_hodnoceni = 0
    for klic, varianty in hodn.items():
        zdroj = klic[2]
        n_hodn[zdroj] += 1
        if klic in ohodnoceno:
            n_ohodn[zdroj] += 1
        elif any(x for labely in varianty for x in labely):
            n_ramec_bez_hodnoceni += 1
        nejvic = 0
        for labely in varianty:
            pocet = sum(1 for x in labely if x)
            n_label[zdroj] += pocet
            nejvic = max(nejvic, pocet)
        if nejvic > 0:
            n_s_ramcem[zdroj] += 1

    # kontrola proti manifestu Studie 3 (zdroj 0 = generované řešení, 1 = učitelské)
    with REF.open(encoding="utf-8", newline="") as fh:
        ref = {r["metric"]: float(r["value"]) for r in csv.DictReader(fh)}
    celkem = n_label["0"] + n_label["1"]
    podil_ai = n_label["0"] / celkem
    assert celkem == int(ref["ramce_n_labelu_celkem"]), (celkem, ref["ramce_n_labelu_celkem"])
    assert abs(podil_ai - ref["ramce_podil_labelu_AI"]) < 5e-5, (podil_ai, ref["ramce_podil_labelu_AI"])

    # rámec bez jediné vyplněné škály se v datech nevyskytuje; jinak by podíl mezi ohodnocenými neplatil
    assert n_ramec_bez_hodnoceni == 0, n_ramec_bez_hodnoceni
    p_ai = n_s_ramcem["0"] / n_hodn["0"]
    p_uc = n_s_ramcem["1"] / n_hodn["1"]
    metriky = [
        ("ramce_n_hodnoceni_AI", n_hodn["0"]),
        ("ramce_n_hodnoceni_ucitel", n_hodn["1"]),
        ("ramce_n_s_ramcem_AI", n_s_ramcem["0"]),
        ("ramce_n_s_ramcem_ucitel", n_s_ramcem["1"]),
        ("ramce_podil_s_ramcem_AI", round(p_ai, 4)),
        ("ramce_podil_s_ramcem_ucitel", round(p_uc, 4)),
        ("ramce_sance_AI", round(p_ai / (1 - p_ai), 4)),
        ("ramce_sance_ucitel", round(p_uc / (1 - p_uc), 4)),
        ("ramce_pomer_sanci_hruby", round((p_uc / (1 - p_uc)) / (p_ai / (1 - p_ai)), 4)),
        ("ramce_n_ohodnocenych_AI", n_ohodn["0"]),
        ("ramce_n_ohodnocenych_ucitel", n_ohodn["1"]),
        ("ramce_podil_s_ramcem_hodnocene_AI", round(n_s_ramcem["0"] / n_ohodn["0"], 4)),
        ("ramce_podil_s_ramcem_hodnocene_ucitel", round(n_s_ramcem["1"] / n_ohodn["1"], 4)),
    ]
    with OUT.open("w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh, lineterminator="\n")
        w.writerow(["metric", "value", "skript", "data_sha", "seed", "datum"])
        for k, v in metriky:
            w.writerow([k, v, SKRIPT, sha, "", date.today().isoformat()])
    for k, v in metriky:
        print(f"{k} = {v}")
    print(f"Kontrola: {celkem} označení, podíl u generovaných {podil_ai:.4f} (sedí na manifest Studie 3)")


if __name__ == "__main__":
    main()
