#!/usr/bin/env python3
"""Generátor přílohy C (doplňkové tabulky) — NEEDITOVAT výstup ručně.

Generuje `kapitoly/cs/appendix-C-supplementary-tables.md` z matice pokrytí
(data/processed/anotace_pokryti.csv) a existujících manifestů (kap4, kap5, kap7).
Vlastní spočítané hodnoty ukládá do `vystupy/tabulky/priloha_c_cisla.csv`;
hodnoty převzaté z jiných manifestů kotví přímo na ně (jediný zdroj pravdy).

Asserty: multiplicita a překryvy musí sedět na kap4 manifest; všechny
odkazované klíče musí v manifestech existovat.

Spuštění: ./.venv/bin/python habilitace-2/analyzy/scripts/17_priloha_c.py
"""
from __future__ import annotations

import csv
import hashlib
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "data" / "processed" / "anotace_pokryti.csv"
TAB = ROOT / "vystupy" / "tabulky"
OUT_MD = ROOT / "kapitoly" / "cs" / "appendix-C-supplementary-tables.md"
OUT_MAN = TAB / "priloha_c_cisla.csv"
# Technické podrobnosti ke Studiím 2 až 4 (párování kazuistik na konci C.1 a oddíly C.2 až C.5); statický text s kotvami
# čísel a výslovně zapsanými kotvami nadpisů, připojí se za C.1 beze změny.
VLOZKA = ROOT / "kapitoly" / "vlozky" / "priloha-c-technicke.md"
SKRIPT = "analyzy/scripts/17_priloha_c.py"

KAMPANE = {
    "K1": ["k1_test_03_24", "k1_test_04_24", "k1_naostro_05_24"],
    "K2": ["k2_setkani10_04_25", "k2_anotace40_04_25", "k2_final351_06_25"],
    "K3": ["k3_zacvik_26", "k3_pilot1_26", "k3_pilot2_26", "k3_final_26"],
}
HUMAN = [e for cols in KAMPANE.values() for e in cols]

# Registr událostí: metadata z DATA_README §2 (jen pseudonymy!); počty se počítají.
# (sloupec tabulky pokrytí | None, popisný název události, období, kódující, poznámka)
# Popisné názvy nahrazují interní identifikátory sloupců (revize G7-064); sloupec
# `llm_anotace_matice_08_24` nese historický název, obsahuje lidské kódy K1.
# Metadata jen v rozsahu, který dokládá DATA_README §2 (revize G7-069): u testu
# z března 2024 „pět souborů“ (kdo kódoval, není doloženo), u zácviku a pilotů K3
# jen rok, u zveřejnění datové sady „podzim 2024“.
REGISTR = [
    "První etapa",
    (None, "Zácvik (pokus)", "prosinec 2023 – únor 2024", "A1, A2, A5, A6",
     "otevřené kódování bez předem daných kategorií, vznik kódovacího stromu"),
    ("k1_test_03_24", "Zkušební kódování 1", "březen 2024", "pět souborů", ""),
    ("k1_test_04_24", "Zkušební kódování 2", "duben 2024", "A1–A4, A7", ""),
    ("k1_naostro_05_24", "Finální kolo", "od května 2024", "A1–A4, A7",
     "dělba práce se záměrným překryvem"),
    ("llm_anotace_matice_08_24", "Souhrnná tabulka kódů", "srpen 2024", "–",
     "lidské kódy sloučené do jedné tabulky"),
    "Druhá etapa",
    ("k2_setkani10_04_25", "Zkušební kódování 1", "duben 2025", "A1, A2, A8–A11", ""),
    ("k2_anotace40_04_25", "Zkušební kódování 2", "duben 2025", "A1, A2, A8–A12", ""),
    (None, "Příprava", "červen 2025", "gpt-4o (strojově)",
     "generování srovnávacích řešení, ne anotace"),
    ("k2_final351_06_25", "Finální kolo", "červen 2025", "A1, A2, A8, A9, A10, A12",
     "zaslepené hodnocení dvojic řešení"),
    "Třetí etapa",
    ("k3_zacvik_26", "Zácvik", "2026", "A2, A12", ""),
    ("k3_pilot1_26", "Zkušební kódování 1", "2026", "A2, A12", ""),
    ("k3_pilot2_26", "Zkušební kódování 2", "2026", "A2, A12", ""),
    ("k3_final_26", "Finální kolo", "březen až září 2026", "A2, A12",
     "dělba práce se záměrným překryvem; uzavřeno 8. září 2026"),
    "Mimo anotační etapy",
    ("hf_publikovano_en", "Zveřejnění datové sady", "podzim 2024", "–",
     "veřejná datová sada, výběr z řezu ze srpna 2024"),
]

# Názvy modelů v próze: klíče manifestu nesou slug (tečka → podtržítko), proto se
# mapují výslovně podle záznamu běhu 26/29 (revize G7-065); neznámý model = chyba.
MODELY = {"glm_5_3": "glm-5.3", "kimi_k3": "kimi-k3"}


def tis(n: int) -> str:
    return f"{n:,}".replace(",", " ")


def dc(x: float, mist: int = 2) -> str:
    return f"{x:.{mist}f}".replace(".", ",")


def load_manifest(name: str) -> dict[str, str]:
    path = TAB / f"{name}.csv"
    with path.open(encoding="utf-8") as fh:
        return {r["metric"]: r["value"] for r in csv.DictReader(fh)}


def main() -> None:
    rows = list(csv.DictReader(SRC.open(encoding="utf-8")))
    sha = hashlib.sha256(SRC.read_bytes()).hexdigest()
    kap4 = load_manifest("kap4_metodologie_cisla")
    kap5 = load_manifest("kap5_korpus_cisla")
    kap7 = load_manifest("kap7_k2_shoda_cisla")

    def val(v) -> int:
        return int(v or 0)

    pocty = {
        e: sum(1 for r in rows if val(r.get(e)) > 0)
        for e in HUMAN + ["llm_anotace_matice_08_24", "hf_publikovano_en"]
    }
    mult = {k: sum(1 for r in rows if sum(1 for e in HUMAN if val(r.get(e)) > 0) == k)
            for k in (1, 2, 3, 4)}
    ge2_ud = sum(1 for r in rows
                 if sum(1 for e in HUMAN if val(r.get(e)) > 0) >= 2)
    nk = [sum(1 for cols in KAMPANE.values()
              if any(val(r.get(e)) > 0 for e in cols)) for r in rows]
    ge2_kamp, ge3_kamp = sum(1 for x in nk if x >= 2), sum(1 for x in nk if x >= 3)

    # tvrdé asserty proti kap4 manifestu (jediná pravda o multiplicitě)
    assert mult[2] == int(kap4["multiplicita_2x"]), (mult[2], kap4["multiplicita_2x"])
    assert mult[3] == int(kap4["multiplicita_3x"])
    assert mult[4] == int(kap4["multiplicita_4x"])
    assert ge2_ud == int(kap4["prekryv_ge2_udalosti"])
    assert ge2_kamp == int(kap4["prekryv_ge2_kampane"])
    assert ge3_kamp == int(kap4["prekryv_ge3_kampane"])

    manifest_rows = [("c1_" + e, pocty[e]) for e in pocty]
    manifest_rows.append(("c2_multiplicita_1x", mult[1]))

    with OUT_MAN.open("w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh, lineterminator="\n")
        w.writerow(["metric", "value", "skript", "data_sha", "seed", "datum"])
        for k, v in manifest_rows:
            w.writerow([k, v, SKRIPT, sha, "", date.today().isoformat()])

    def a_c(key: str, n: int) -> str:
        return f"{tis(n)} <!-- manifest priloha_c_cisla: {key}={n} -->"

    def a(man: str, key: str, prose: str, raw: str) -> str:
        return f"{prose} <!-- manifest {man}: {key}={raw} -->"

    def a4(key: str) -> str:
        return a("kap4_metodologie_cisla", key, tis(int(kap4[key])), kap4[key])

    md: list[str] = []
    md.append("# Příloha C. Doplňkové tabulky a analýzy")
    md.append("")
    md.append("> Jazyk souboru: CZ (autoritativní; habilitace-2 nemá EN zrcadlo)")
    md.append("> Typ kapitoly: příloha (doplňkové tabulky)")
    md.append(f"> Podkladová data a analýzy: {SKRIPT} ← data/processed/anotace_pokryti.csv"
              " + manifesty kap4/kap5/kap7")
    md.append(f"> GENEROVÁNO SKRIPTEM {date.today().isoformat()} – NEEDITOVAT RUČNĚ,"
              " regenerovat skriptem 17")
    md.append("")
    md.append("Příloha uvádí registr anotačních událostí a technické podrobnosti ke")
    md.append("Studiím 2 až 4. Anotační událostí rozumíme jedno kolo anotování uvnitř")
    md.append("etapy, například zácvik, zkušební kódování nebo finální kolo. Veřejná je i")
    md.append("[úplná tabulka](https://github.com/JanNehyba/edustories-habilitation/blob/main/data/processed/anotace_pokryti.csv), která u každé kazuistiky ukazuje, kterými koly anotování prošla (Nehyba, 2026).")
    if VLOZKA.exists():
        md.append("Oddíl C.2 doplňuje kapitolu 6, oddíl C.3 kapitolu 7 a oddíly C.4 a C.5 kapitolu 8.")
    md.append("")
    md.append("## C.1 Registr anotačních událostí")
    md.append("")
    md.append("Tabulka C.1 uvádí všechny události. Počty udávají kazuistiky, které se podařilo spárovat s jednotným identifikátorem"
              " korpusu, a proto se místy liší od počtů v kapitolách. Ve finálním kole první etapy jde"
              f" o {a_c('c1_k1_naostro_05_24', pocty['k1_naostro_05_24'])}"
              " kazuistik z anotačních listů, v souhrnné tabulce lidských kódů"
              f" o {a_c('c1_llm_anotace_matice_08_24', pocty['llm_anotace_matice_08_24'])}"
              " kazuistik. Studie 1 pracuje s"
              f" {a('kap5_korpus_cisla', 'n_k1_rez', tis(int(kap5['n_k1_rez'])), kap5['n_k1_rez'])}"
              " kazuistikami z téže tabulky. Ze záznamů se shodným začátkem popisu ponechává jen první a vynechává"
              " záznamy, u nichž zůstalo pole pro typ chování prázdné. Ve druhé etapě"
              f" uvádí registr {a_c('c1_k2_final351_06_25', pocty['k2_final351_06_25'])}"
              " kazuistik s jednotným identifikátorem ze všech souborů finálního kola."
              " Kapitola 7 počítá"
              f" {a('kap7_k2_shoda_cisla', 'n_kazuistik', tis(int(kap7['n_kazuistik'])), kap7['n_kazuistik'])}"
              " dvojic řešení, část z nich jednotný identifikátor nemá.")
    md.append("")
    md.append("**Tabulka C.1.** Anotační události tří etap.")
    md.append("")
    md.append("```{=latex}")
    md.append("\\footnotesize")
    md.append("```")
    md.append("")
    md.append("| Událost | Období | Kódující | Kazuistik | Poznámka |")
    md.append("|:------------------|:-------|:-----------|:-------|:----------------|")
    for radek in REGISTR:
        if isinstance(radek, str):   # nadpis skupiny řádků
            md.append(f"| *{radek}* | | | | |")
            continue
        sloupec, nazev, obdobi, kdo, pozn = radek
        n_cell = a_c("c1_" + sloupec, pocty[sloupec]) if sloupec else "–"
        md.append(f"| {nazev} | {obdobi} | {kdo} | {n_cell} | {pozn} |")
    md.append("")
    md.append("```{=latex}")
    md.append("\\normalsize")
    md.append("```")
    md.append("")
    md.append("*Poznámka.* A1 až A12 jsou projektové pseudonymy anotátorek, táž osoba"
              " vystupuje pod týmž pseudonymem ve všech etapách a kapitolách. Veřejná tabulka hodnocení Studie 3"
              " označuje anotátorky vlastními kódy A1–A6, které projektovým pseudonymům neodpovídají."
              " Údaj „pět souborů“ u prvního zkušebního kódování znamená pět"
              " pracovních souborů zkušebního kola, které nejsou vedeny pod pseudonymy."
              " „–“ = údaj není k dispozici nebo se události netýká.")
    md.append("")
    if VLOZKA.exists():
        md.extend(VLOZKA.read_text(encoding="utf-8").replace("\r\n", "\n").rstrip("\n").split("\n"))
        md.append("")
    md.append("---")
    md.append("")
    md.append("### Kontrolní seznam před finalizací (build tento blok stripuje)")
    md.append("")
    md.append("- [x] Každé tvrdé číslo má kotvu na manifest nebo `<!-- necislo -->` (generováno skriptem)")
    md.append("- [x] Tabulky číslované C.1–C.3, s uvedeným zdrojem")
    md.append("- [x] Anonymizace: pouze pseudonymy A1–A12")
    md.append("- [x] Žádný em-dash; en-dash jen v rozsazích")
    md.append("- [x] Po přepočtu matice pokrytí s finální třetí etapou regenerováno skriptem 17 (řádek K3 finál; 8. 9. 2026)")
    md.append("")

    md = [line[:-1].replace("*Poznámka. ", "*Poznámka.* ", 1)
          if line.startswith("*Poznámka. ") and line.endswith("*") else line for line in md]
    OUT_MD.write_text("\n".join(md), encoding="utf-8", newline="\n")
    print(f"Manifest: {len(manifest_rows)} metrik → {OUT_MAN.relative_to(ROOT)}")
    print(f"Příloha C: {len(md)} řádků → {OUT_MD.relative_to(ROOT)}")
    # kotvy nadpisů a klikací křížové odkazy doplní brána 97 (12. 10. 2026);
    # --bez-odkazu ji vynechá (když na kapitolách souběžně pracuje jiný agent)
    import subprocess
    import sys
    if "--bez-odkazu" in sys.argv:
        return
    subprocess.run([sys.executable, str(Path(__file__).with_name("97_krizove_odkazy.py")), "--apply"],
                   check=True)


if __name__ == "__main__":
    main()
