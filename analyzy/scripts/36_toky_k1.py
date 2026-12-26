#!/usr/bin/env python3
"""Toky chování → řešení → dopad v první anotační etapě (Studie 1, obrázek 5.6).

Každá kazuistika se počítá jednou, podle první uvedené kategorie v každé ze tří dimenzí.
U chování se přeskakuje „Diagnóza“, kterou kniha z popisu typů chování vyřazuje.
Typy chování jsou sloučené do pěti okruhů z oddílu 5.3, u řešení zůstává šest nejčastějších typů
a zbytek tvoří „jiná řešení“. Kazuistiky, kterým některá ze tří dimenzí chybí, se vynechávají.

Vstup:  data/processed/k1_rez_ids.csv (jen čtení; bez textů kazuistik)
Výstup: vystupy/tabulky/kap5_toky.csv a kap5_toky_cisla.csv

Kontrola: počet kazuistik v řezu musí souhlasit s klíčem n_k1_rez v kap5_korpus_cisla.csv
a každá nová kategorie, kterou skript nezná, ho zastaví.
"""
from __future__ import annotations

import csv
import hashlib
from collections import Counter
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "data" / "processed" / "k1_rez_ids.csv"
TAB = ROOT / "vystupy" / "tabulky"
SKRIPT = "analyzy/scripts/36_toky_k1.py"
PRAZDNE = {"", "-", "?", "nan", "NA"}

CHOVANI = {
    "Fyzická agrese": "agrese a šikana",
    "Verbální agrese": "agrese a šikana",
    "Šikana": "agrese a šikana",
    "Verbální narušování výuky": "narušování výuky",
    "Neverbální narušování výuky": "narušování výuky",
    "Nevěnování se výuce/Nepozornost při výuce": "potíže s prací v hodině",
    "Neplnění školních povinností/nepřipravenost na výuku": "potíže s prací v hodině",
    "Nezvládání výuky": "potíže s prací v hodině",
    "Porušování třídních/školních pravidel": "porušování pravidel a absence",
    "Problémy s docházkou": "porušování pravidel a absence",
    "Lhaní a podvody": "porušování pravidel a absence",
    "Emoční výbuchy": "emoční výbuchy a sebedestruktivní chování",
    "Sebedestruktivní chování": "emoční výbuchy a sebedestruktivní chování",
}
# sjednocení překlepů ve zdrojové tabulce; ostatní názvy zůstávají
OPRAVY = {"rozhovor": "Rozhovor", "Spolupráce s odbonríky": "Spolupráce s odborníky", "Částěčný úspěch": "Částečný úspěch"}
RESENI = {"Rozhovor", "Spolupráce s odborníky", "Podpora", "Důsledky", "Upozornění", "Přemístění žáka", "Práce s kolektivem",
          "Nerespektující komunikace", "Dohoda", "(Kázeňské) Tresty", "Fyzické zakročení", "Proaktivní řešení"}
DOPAD = {"Dlouhodobý úspěch", "Částečný úspěch", "Krátkodobý úspěch", "Neúspěch"}


def prvni(text: str, zname: set[str], preskocit: set[str] = frozenset()) -> str | None:
    for cast in (text or "").split(","):
        kod = OPRAVY.get(cast.strip(), cast.strip())
        if kod in PRAZDNE or kod in preskocit:
            continue
        if kod not in zname:
            raise SystemExit(f"Neznámá kategorie: {kod!r}")
        return kod
    return None


def main() -> None:
    with SRC.open(encoding="utf-8", newline="") as fh:
        rows = list(csv.DictReader(fh))
    with (TAB / "kap5_korpus_cisla.csv").open(encoding="utf-8", newline="") as fh:
        ocekavano = {r["metric"]: float(r["value"]) for r in csv.DictReader(fh)}["n_k1_rez"]
    if len(rows) != ocekavano:
        raise SystemExit(f"Řez má {len(rows)} kazuistik, manifest uvádí {ocekavano}.")

    trojice = []
    for r in rows:
        ch = prvni(r["problems_annotated"], set(CHOVANI), {"Diagnóza"})
        re_ = prvni(r["solutions_annotated"], RESENI)
        do = prvni(r["implications_annotated"], DOPAD)
        if ch and re_ and do:
            trojice.append((CHOVANI[ch], re_, do))
    nejcastejsi = [k for k, _ in Counter(t[1] for t in trojice).most_common(6)]
    toky = Counter((ch, re_ if re_ in nejcastejsi else "Jiná řešení", do) for ch, re_, do in trojice)

    with (TAB / "kap5_toky.csv").open("w", encoding="utf-8", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["chovani", "reseni", "dopad", "n"])
        w.writerows([*k, n] for k, n in sorted(toky.items()))

    sha = hashlib.sha256(SRC.read_bytes()).hexdigest()
    man = {"toky_n": len(trojice), "toky_vynechano": len(rows) - len(trojice)}
    for nazev, i in (("chovani", 0), ("reseni", 1), ("dopad", 2)):
        soucet = Counter()
        for k, n in toky.items():
            soucet[k[i]] += n
        for k, n in soucet.items():
            man[f"toky_{nazev}:{k}"] = n
    with (TAB / "kap5_toky_cisla.csv").open("w", encoding="utf-8", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["metric", "value", "skript", "data_sha", "seed", "datum"])
        w.writerows([k, v, SKRIPT, sha, "", date.today().isoformat()] for k, v in man.items())
    print(f"{len(trojice)} kazuistik, vynecháno {len(rows) - len(trojice)}, {len(toky)} toků; řešení: {nejcastejsi}")


if __name__ == "__main__":
    main()
