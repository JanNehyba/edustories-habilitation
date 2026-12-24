# Jak ověřit čísla v knize

**Najít číslo.** V tabulce dole najděte soubor, otevřete ho ve složce `vystupy/tabulky/` a číslo porovnejte.

**Přepočítat v prohlížeči.** [Spusťte Binder](https://mybinder.org/v2/gh/JanNehyba/edustories-habilitation/HEAD?urlpath=rstudio). První spuštění trvá asi čtvrt hodiny. V RStudiu otevřete notebook ve složce `analyzy/notebooks/` a klikněte na **Render**.

| Notebook | Kapitola |
|---|---|
| `10_korpus.qmd` | 5 |
| `20_kodovani_llm.qmd` | 6 |
| `30_ai_vs_ucitel.qmd` | 7 (počítá asi čtvrt hodiny) |
| `40_kvalita.qmd` | 8 |

**Přepočítat na vlastním počítači.** Spusťte `python reproduce.py`, požadavky uvádí [README](README.md).

Hranici délky, výběr kazuistik a délky řešení z veřejných dat spočítat nejde, protože texty kazuistik v repozitáři nejsou.

## Kde je která tabulka a obrázek

| V knize | Přesná čísla | Kód obrázku |
|---|---|---|
| obrázek 2.1 (výklad, ne měření) | `kap2_polohy_ramcu.csv` | `fig_02_prostor.py` |
| hranice délky pro zveřejnění (oddíl 3.3) | `kap3_delka_cisla.csv` | |
| tabulky 5.1 a 5.2 | `kap5_korpus_cisla.csv` | |
| obrázek 5.1 | `kap5_vek_rozdeleni.csv` | `fig_05_hloubka.R` |
| obrázek 5.2 | `kap5_k1_kategorie.csv` | `fig_05_hloubka.R` |
| obrázek 5.3 | `kap5_k1_kategorie.csv` | `fig_05_korpus.R` |
| obrázek 5.4 | `kap5_kovyskyt.csv` | `fig_05_hloubka.R` |
| obrázek 5.5 | `kap5_dopad_podle_reseni.csv` | `fig_05_hloubka.R` |
| obrázek 5.6 | `kap5_toky.csv` (výpočet `36_toky_k1.py`) | `fig_05_toky.R` |
| tabulky 6.1 a 6.2 | `kap6_kodovani_cisla.csv` | |
| obrázek 6.1 | `kap6_shoda_kategorie.csv` | `fig_06_shoda.R` |
| výběr 324 kazuistik (oddíl 7.2) | `kap7_vyber_cisla.csv` | |
| tabulka 7.1, obrázky 7.1 a 7.2 | `kap7_k2_shoda_cisla.csv` | `fig_07_hloubka.R`, `fig_07_k2.R` |
| tabulka 7.2, obrázek 7.3 | `kap7_polohy_ramcu_cisla.csv` (výpočet `37_polohy_ramcu.R`) | `fig_07_polohy.R` |
| tabulky 8.1 a 8.2 | `kap8_kvalita_cisla.csv` | |
| obrázek 8.1 | `kap8_matice_zamen.csv` | `fig_08_kvalita.R` |
| tabulka 8.3 | `kap8_reseni_dopad.csv` | |
| tabulka 8.4, obrázek 8.2 | `kap8_predikce_cisla.csv` | `fig_08_predikce.R` |
| obrázek C.1 | `kap6_konfuzni_matice.csv` | `fig_06_shoda.R` |
| tabulka C.2 | `kap7_k2_shoda_cisla.csv` | |
| tabulka C.3 | `kap8_kvalita_cisla.csv`, `kap8_segmenty.csv` | |
| tabulka C.4 | `kap8_predikce_vysledky.csv` | |

Kód obrázků je ve složce `analyzy/scripts/`. Obrázek 4.1 vychází z tabulky C.1.
