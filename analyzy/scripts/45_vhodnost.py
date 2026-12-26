#!/usr/bin/env python3
"""Co vypovídá hodnocená vhodnost a co ji (ne)zkreslilo (oddíly 7.3 a 7.4).

Vstup (jen čtení): data druhé etapy z OSF (texty řešení, neveřejně zpracované), data/processed/kap7_hodnoceni_pseudo.csv (hodnocení
s opravenými štítky, pseudonymy), k3_wide.csv, k1_rez_ids.csv, k1_vypravec.csv, id_crosswalk.csv a tabulka korpusu z 22. 8. 2024.
Výstup: data/processed/kap7_stastny_konec.csv (Id, prisne, volne: popisuje generované řešení i příznivý výsledek? 0/1),
        vystupy/tabulky/kap7_vhodnost_cisla.csv.

1. Souvisí vhodnost učitelských řešení z druhé etapy (průměr anotátorek, které týž text nehodnotily ve třetí) s hodnocením třetí etapy
   a s dopadem posouzeným zvlášť v první a ve třetí etapě? Spearmanův koeficient, interval převzorkováním kazuistik (2 000, seed 20261225).
2. Domyšlený příznivý výsledek: vzorce hledají věty, které zlepšení oznamují jako hotovou věc. Věty s aby, dokud, pokud, kdyby se nepočítají
   (popisují záměr nebo podmínku), stejně tak věty s když. Přísná podoba hledá zlepšení situace nebo žáka, volná i mírnější ohlas (souhlasil, spolupracoval, začal se zapojovat).
3. Závisí rozdíl ve vhodnosti na délce praxe učitele? Prostá regrese rozdílu dvojice na délce praxe.

Spuštění: python analyzy/scripts/45_vhodnost.py
"""
from __future__ import annotations

import re
import sys
import unicodedata
from pathlib import Path

import numpy as np
import pandas as pd

R = Path(__file__).resolve().parents[2]
OSF = R / "data/externi/osf-aied-ndtkz/anotace_final_data_bezdiakritiky.csv"
MAT = R / "data/raw/korpus/matice/Poslední záloha databáze 4.9.2024/matrix-annotated-22-08-2024 (2).csv"
PROC, TAB = R / "data/processed", R / "vystupy/tabulky"
SKRIPT = "analyzy/scripts/45_vhodnost.py"
KDO = r"(?:zak|zakyn|zaci|zaku|chlap|hoch|divk|student|dite|deti|trida|tride|kluk|skupin|obe|oba|spoluzac)\w*"
CO = r"(?:situac|atmosfer|klima|chovan|vztah|spoluprac|incident|konflikt|napeti|problem|vyuk|hodin|kazen)\w*"
LEPE = r"(?:zlepsi|uklidni|zklidni|stabilizova|normalizova|ustali|zmirni|vyresi|urovna|podari|darilo|prestal|ubyl|snizil)\w*"
PRISNE = [rf"\b{CO}\b.{{0,60}}\b{LEPE}", rf"\b{KDO}\b.{{0,60}}\b{LEPE}", r"\bpostupne se\b.{0,60}\b(?:dari|zlepsi|zaca|uklidn|zapoj|otevr|zklidn)\w*",
          r"\b(?:diky tomu|vysledkem (?:bylo|byla|byl)|coz vedlo|to vedlo|vedlo to k|coz pomohlo|to pomohlo|pomohlo to|podarilo se)\b"]
VOLNE = PRISNE + [r"\b(?:souhlasil|omluvil|pochopil|ocenil|spolupracoval|zareagoval|uznal|otevrel|zacal|zacala|zacali)\w*\b"]
ZAMER = re.compile(r"\b(?:aby|abych|abychom|dokud|pokud|kdyby|kdyz|kdy se|jestli|jestlize|az|kdykoli|zda|bude|budou)\b")
# pseudonymy Studie 3 (A1 až A6), které hodnotily i ve třetí etapě a v první etapě; z příslušného srovnání se vynechávají
VE_TRETI, V_PRVNI = {"A1", "A6"}, {"A2", "A6"}


def ascii_(t: str) -> str:
    return unicodedata.normalize("NFKD", str(t)).encode("ascii", "ignore").decode().lower()


def klauze(t: str) -> list[str]:
    ven = []
    for v in re.split(r"[.!?;]\s*", ascii_(t)):
        zamer = False
        for k in re.split(r",\s*", v):
            zamer = bool(ZAMER.search(k)) or (zamer and not re.match(r"(?:a|ale|coz|diky|postupne|nakonec|proto)\b", k))
            if not zamer:
                ven.append(k)
    return ven


def najdi(t: str, vzory: list[str]) -> str:
    for k in klauze(t):
        for i, p in enumerate(vzory):
            if re.search(p, k) and not (i >= len(PRISNE) and re.search(r"\b(?:jsem|jsme)\b", k)):  # volný vzor jen o jiných než o pisateli
                return k
    return ""


def spearman(a: pd.Series, b: pd.Series, rng) -> tuple:
    x = pd.concat([a, b], axis=1).dropna().to_numpy(float)
    rho = lambda z: np.corrcoef(pd.Series(z[:, 0]).rank(), pd.Series(z[:, 1]).rank())[0, 1]
    q = np.percentile([rho(x[rng.integers(0, len(x), len(x))]) for _ in range(2000)], [2.5, 97.5])
    return round(rho(x), 4), round(q[0], 4), round(q[1], 4), len(x)


def main() -> None:
    m, rng = {}, np.random.default_rng(20261225)
    h = pd.read_csv(PROC / "kap7_hodnoceni_pseudo.csv"); h = h[h["Otazka"].str.contains("vhodna")]
    prumer = lambda bez: h[~h["anotator_name"].isin(bez)].pivot_table(index="Id", columns="Reseni_gen_AI", values="Hodnoceni", aggfunc="mean")
    p = prumer(set()).rename(columns={0: "ai", 1: "ucitel"}).join(prumer(VE_TRETI).rename(columns={0: "ai_b3", 1: "ucitel_b3"})).join(
        prumer(V_PRVNI).rename(columns={0: "ai_b1", 1: "ucitel_b1"}))
    d = pd.read_csv(OSF, encoding="cp1250", low_memory=False); text = next(c for c in d.columns if "ešen" in c and "gen" not in c)
    # text ke zdroji: většinový štítek, stejně jako u hodnocení
    T = {z: d[d["Reseni_gen_AI"] == z].groupby("Id")[text].agg(lambda s: s.mode().iloc[0]) for z in (0, 1)}
    k = pd.DataFrame({"prisne": T[0].map(lambda t: int(bool(najdi(t, PRISNE)))), "volne": T[0].map(lambda t: int(bool(najdi(t, VOLNE))))})
    k.rename_axis("Id").reset_index().to_csv(PROC / "kap7_stastny_konec.csv", index=False)
    if "--ukaz" in sys.argv:
        for z, n in ((PRISNE, "přísně"), (VOLNE, "volně")):
            s = T[0].map(lambda t: najdi(t, z)); s = s[s != ""].sample(30, random_state=3); print(n, *[f"  {i}: {x[:150]}" for i, x in s.items()], sep="\n")
        s = T[0][k["volne"] == 0].sample(12, random_state=3); print("nenalezeno", *[f"  {i}: {x.strip()[-170:]}" for i, x in s.items()], sep="\n")
    rozdil = lambda ids: round(h[h.Id.isin(ids) & (h.Reseni_gen_AI == 1)].Hodnoceni.mean() - h[h.Id.isin(ids) & (h.Reseni_gen_AI == 0)].Hodnoceni.mean(), 4)
    m["rozdil_vse"] = rozdil(k.index)
    for v in ("prisne", "volne"):
        m[f"konec_podil_{v}"] = round(k[v].mean(), 4); m[f"konec_n_bez_{v}"] = int((k[v] == 0).sum()); m[f"konec_rozdil_bez_{v}"] = rozdil(k.index[k[v] == 0])
    m["konec_podil_ucitel_prisne"] = round(T[1].map(lambda t: bool(najdi(t, PRISNE))).mean(), 4)
    # Id Studie 3 → kazuistika: id tabulky korpusu, při více řádcích téhož id nejbližší délka popisu (jako 38_vyber_k2.py)
    M = pd.read_csv(MAT, dtype=str, keep_default_na=False); M["id"] = M["id"].astype(int); popis = d.groupby("Id")["Popis"].first()
    delka = lambda t: len(re.sub(r"[^a-z0-9]", "", ascii_(t)))
    radek = {i: M[M["id"] == i]["description_cs"].map(lambda t: abs(delka(t) - delka(q))).idxmin() for i, q in popis.items()}
    fp = lambda x: re.sub(r"[^0-9a-zá-ž]", "", unicodedata.normalize("NFC", str(x)).lower())[:120]
    p["fp"] = pd.Series({i: fp(M.loc[r, "description_cs"]) for i, r in radek.items()})
    rez = pd.read_csv(PROC / "k1_rez_ids.csv", dtype=str)
    p = p.reset_index().merge(rez[["fp", "mat_id", "case_uid", "implications_annotated"]], on="fp", how="left").merge(
        pd.read_csv(PROC / "k1_vypravec.csv", dtype={"mat_id": str})[["mat_id", "praxe_roky"]], on="mat_id", how="left")
    k3 = pd.read_csv(PROC / "k3_wide.csv"); a12 = k3[k3["anotator"] == "A12"].set_index("case_uid")
    por = {"Neúspěch": 0, "Krátkodobý úspěch": 1, "Dlouhodobý úspěch": 2}
    p["v3"] = p["case_uid"].map(pd.to_numeric(a12["vhodnost"], errors="coerce")); p["d3"] = p["case_uid"].map(a12["dopad"]).map(por)
    # dopad první etapy: první uvedený kód, stejně jako v kap8 (25_k1_k3_parovani.py); „Částěčný“ je překlep zdrojové tabulky
    p["d1"] = p["implications_annotated"].fillna("").str.split(",").str[0].str.strip().str.replace("Částěčný", "Částečný").map(por | {"Částečný úspěch": 1}); m["n_sparovano_s_rezem"] = int(p["mat_id"].notna().sum())
    for a, b in (("ucitel", "v3"), ("ucitel", "d3"), ("ucitel", "d1"), ("ai", "d3"), ("ai", "d1")):
        r = spearman(p[f"{a}_b{b[1]}"], p[b], rng); m.update({f"rho_{a}_{b}": r[0], f"rho_{a}_{b}_lo": r[1], f"rho_{a}_{b}_hi": r[2], f"rho_{a}_{b}_n": r[3]})
    q = p[["ucitel", "ai", "praxe_roky"]].dropna(); y, x = q["ucitel"] - q["ai"], q["praxe_roky"] / 10
    b = np.polyfit(x, y, 1)[0]; B = [np.polyfit(x.to_numpy()[i], y.to_numpy()[i], 1)[0] for i in (rng.integers(0, len(q), len(q)) for _ in range(2000))]
    m.update({"praxe_n": len(q), "praxe_median": q["praxe_roky"].median(), "praxe_sklon_na_10_let": round(b, 4),
              "praxe_sklon_lo": round(np.percentile(B, 2.5), 4), "praxe_sklon_hi": round(np.percentile(B, 97.5), 4)})
    (TAB / "kap7_vhodnost_cisla.csv").write_text("metric,value,skript\n" + "".join(f"{a},{b},{SKRIPT}\n" for a, b in m.items()), encoding="utf-8")
    print("\n".join(f"{a} = {b}" for a, b in m.items()))


if __name__ == "__main__":
    main()
