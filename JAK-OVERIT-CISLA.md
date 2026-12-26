# Jak ověřit čísla v knize

**1. Najít číslo.** Najděte v tabulce dole řádek, otevřete soubor ve sloupci „Přesná čísla“ a porovnejte.

**2. Přepočítat v prohlížeči.** [Spusťte Binder](https://mybinder.org/v2/gh/JanNehyba/edustories-habilitation/HEAD?urlpath=rstudio), první spuštění trvá asi čtvrt hodiny. V RStudiu otevřete soubor ze sloupce „Co je počítá“:

- soubor `.qmd` (složka `analyzy/notebooks/`): klikněte na **Render**
- soubor `.R` (složka `analyzy/scripts/`): klikněte na **Source**
- soubor `.py` (složka `analyzy/scripts/`): v záložce Terminal napište `python3 analyzy/scripts/` a jméno souboru

Všechny výpočty dohromady trvají v Binderu asi čtvrt hodiny.

**3. Přepočítat na vlastním počítači.** Spusťte `python reproduce.py`, požadavky uvádí [README](README.md).

## Co je kde

| V knize | Přesná čísla | Co je počítá | Obrázek kreslí |
|---|---|---|---|
| obrázek 2.1 (výklad, ne měření) | [`kap2_polohy_ramcu.csv`](vystupy/tabulky/kap2_polohy_ramcu.csv) | přímo data | [`fig_02_prostor.py`](analyzy/scripts/fig_02_prostor.py) |
| oddíl 3.2, délka praxe vypravěčů | [`kap5_vypravec_cisla.csv`](vystupy/tabulky/kap5_vypravec_cisla.csv) | přímo data, sloupec `praxe_roky` v [`k1_vypravec.csv`](data/processed/k1_vypravec.csv) |  |
| oddíl 3.3, hranice délky | [`kap3_delka_cisla.csv`](vystupy/tabulky/kap3_delka_cisla.csv) | z veřejných dat spočítat nejde |  |
| oddíl 3.3, počet záznamů veřejné sady | [`kap3_sada_cisla.csv`](vystupy/tabulky/kap3_sada_cisla.csv) | [`46_verejna_sada.py`](analyzy/scripts/46_verejna_sada.py) (sadu je třeba stáhnout z Hugging Face) |  |
| obrázek 4.2 | [`kap5_korpus_cisla.csv`](vystupy/tabulky/kap5_korpus_cisla.csv), [`kap6_kodovani_cisla.csv`](vystupy/tabulky/kap6_kodovani_cisla.csv), [`kap7_k2_shoda_cisla.csv`](vystupy/tabulky/kap7_k2_shoda_cisla.csv), [`kap8_kvalita_cisla.csv`](vystupy/tabulky/kap8_kvalita_cisla.csv) | [`10_korpus.qmd`](analyzy/notebooks/10_korpus.qmd), [`20_kodovani_llm.qmd`](analyzy/notebooks/20_kodovani_llm.qmd), [`30_ai_vs_ucitel.qmd`](analyzy/notebooks/30_ai_vs_ucitel.qmd), [`40_kvalita.qmd`](analyzy/notebooks/40_kvalita.qmd) | [`fig_04_kazuistiky.R`](analyzy/scripts/fig_04_kazuistiky.R) |
| oddíl 4.1, od záznamů ke kazuistikám Studie 1 | [`kap4_vyber_cisla.csv`](vystupy/tabulky/kap4_vyber_cisla.csv) | z veřejných dat spočítat nejde |  |
| tabulky 5.1 a 5.2 | [`kap5_korpus_cisla.csv`](vystupy/tabulky/kap5_korpus_cisla.csv) | [`10_korpus.qmd`](analyzy/notebooks/10_korpus.qmd) |  |
| oddíly 5.3 a 5.4, označení pisatele, záměny kategorií a velké rozdíly | [`kap5_typy_cisla.csv`](vystupy/tabulky/kap5_typy_cisla.csv) | [`50_shoda_chovani.R`](analyzy/scripts/50_shoda_chovani.R) |  |
| obrázek 5.1 | [`kap5_vek_rozdeleni.csv`](vystupy/tabulky/kap5_vek_rozdeleni.csv) | [`10_korpus.qmd`](analyzy/notebooks/10_korpus.qmd) | [`fig_05_hloubka.R`](analyzy/scripts/fig_05_hloubka.R) |
| obrázek 5.2 | [`kap5_k1_kategorie.csv`](vystupy/tabulky/kap5_k1_kategorie.csv) | [`10_korpus.qmd`](analyzy/notebooks/10_korpus.qmd) | [`fig_05_hloubka.R`](analyzy/scripts/fig_05_hloubka.R) |
| obrázek 5.3 | [`kap5_k1_kategorie.csv`](vystupy/tabulky/kap5_k1_kategorie.csv) | [`10_korpus.qmd`](analyzy/notebooks/10_korpus.qmd) | [`fig_05_korpus.R`](analyzy/scripts/fig_05_korpus.R) |
| obrázek 5.4 | [`kap5_kovyskyt.csv`](vystupy/tabulky/kap5_kovyskyt.csv) | [`10_korpus.qmd`](analyzy/notebooks/10_korpus.qmd) | [`fig_05_hloubka.R`](analyzy/scripts/fig_05_hloubka.R) |
| obrázek 5.5 | [`kap5_dopad_podle_reseni.csv`](vystupy/tabulky/kap5_dopad_podle_reseni.csv) | [`10_korpus.qmd`](analyzy/notebooks/10_korpus.qmd) | [`fig_05_hloubka.R`](analyzy/scripts/fig_05_hloubka.R) |
| tabulka 5.3 | [`kap5_praxe.csv`](vystupy/tabulky/kap5_praxe.csv) | [`43_praxe.R`](analyzy/scripts/43_praxe.R) |  |
| tabulka 5.4, oddíl 5.6 | [`kap5_dvojice.csv`](vystupy/tabulky/kap5_dvojice.csv), [`kap5_dvojice_cisla.csv`](vystupy/tabulky/kap5_dvojice_cisla.csv) | [`41_dvojice.R`](analyzy/scripts/41_dvojice.R) |  |
| oddíl 5.6, kódy modelu, který označení úspěchu neviděl | [`kap5_model_oznaceni_cisla.csv`](vystupy/tabulky/kap5_model_oznaceni_cisla.csv) | [`47_model_bez_oznaceni.R`](analyzy/scripts/47_model_bez_oznaceni.R) |  |
| obrázek 5.6 | [`kap5_toky.csv`](vystupy/tabulky/kap5_toky.csv) | [`36_toky_k1.py`](analyzy/scripts/36_toky_k1.py) | [`fig_05_toky.R`](analyzy/scripts/fig_05_toky.R) |
| oddíly 5.3, 5.4, 6.4 a 9.2, doplňující počty řešení (rozhovor, napomenutí a postihy) | [`kap57_doplnky_cisla.csv`](vystupy/tabulky/kap57_doplnky_cisla.csv) | [`35_doplnky_cisla.py`](analyzy/scripts/35_doplnky_cisla.py) |  |
| tabulky 6.1 a 6.2 | [`kap6_kodovani_cisla.csv`](vystupy/tabulky/kap6_kodovani_cisla.csv) | [`20_kodovani_llm.qmd`](analyzy/notebooks/20_kodovani_llm.qmd) |  |
| obrázek 6.1 | [`kap6_shoda_kategorie.csv`](vystupy/tabulky/kap6_shoda_kategorie.csv) | [`20_kodovani_llm.qmd`](analyzy/notebooks/20_kodovani_llm.qmd) | [`fig_06_shoda.R`](analyzy/scripts/fig_06_shoda.R) |
| tabulka C.2, oddíly 6.3 až 6.5 | [`kap6_shoda_chovani.csv`](vystupy/tabulky/kap6_shoda_chovani.csv), [`kap6_shoda_reseni.csv`](vystupy/tabulky/kap6_shoda_reseni.csv), [`kap6_shoda_reseni_cisla.csv`](vystupy/tabulky/kap6_shoda_reseni_cisla.csv) | [`50_shoda_chovani.R`](analyzy/scripts/50_shoda_chovani.R), [`44_shoda_reseni.R`](analyzy/scripts/44_shoda_reseni.R) |  |
| oddíl 7.2, výběr 324 kazuistik | [`kap7_vyber_cisla.csv`](vystupy/tabulky/kap7_vyber_cisla.csv) | z veřejných dat spočítat nejde |  |
| oddíl 7.2, délka řešení | [`kap7_delky_cisla.csv`](vystupy/tabulky/kap7_delky_cisla.csv) | z veřejných dat spočítat nejde |  |
| oddíl 7.2, hodnocení ukázkové kazuistiky | [`kap57_doplnky_cisla.csv`](vystupy/tabulky/kap57_doplnky_cisla.csv) | [`35_doplnky_cisla.py`](analyzy/scripts/35_doplnky_cisla.py) |  |
| tabulka 7.1, obrázky 7.1 a 7.2 | [`kap7_k2_shoda_cisla.csv`](vystupy/tabulky/kap7_k2_shoda_cisla.csv) | [`30_ai_vs_ucitel.qmd`](analyzy/notebooks/30_ai_vs_ucitel.qmd) | [`fig_07_hloubka.R`](analyzy/scripts/fig_07_hloubka.R), [`fig_07_k2.R`](analyzy/scripts/fig_07_k2.R) |
| oddíly 7.3 a 7.4, co vypovídá vhodnost, domyšlené konce, délka praxe | [`kap7_vhodnost_cisla.csv`](vystupy/tabulky/kap7_vhodnost_cisla.csv) | z veřejných dat spočítat nejde |  |
| oddíl 7.4, výsledek bez kazuistik ze zkušebního kódování | [`kap7_bez_zkusebnich_cisla.csv`](vystupy/tabulky/kap7_bez_zkusebnich_cisla.csv) | [`49_bez_zkusebnich.R`](analyzy/scripts/49_bez_zkusebnich.R) |  |
| oddíl 7.4, jak často byly rozpoznány rámce | [`kap7_ramce_podily_cisla.csv`](vystupy/tabulky/kap7_ramce_podily_cisla.csv) | [`32_ramce_podily.py`](analyzy/scripts/32_ramce_podily.py) |  |
| tabulka 7.2, obrázek 7.3 | [`kap7_polohy_ramcu_cisla.csv`](vystupy/tabulky/kap7_polohy_ramcu_cisla.csv) | [`37_polohy_ramcu.R`](analyzy/scripts/37_polohy_ramcu.R) | [`fig_07_polohy.R`](analyzy/scripts/fig_07_polohy.R) |
| tabulky 8.1 a 8.2 | [`kap8_kvalita_cisla.csv`](vystupy/tabulky/kap8_kvalita_cisla.csv) | [`40_kvalita.qmd`](analyzy/notebooks/40_kvalita.qmd) |  |
| obrázek 8.1 | [`kap8_matice_zamen.csv`](vystupy/tabulky/kap8_matice_zamen.csv) | [`40_kvalita.qmd`](analyzy/notebooks/40_kvalita.qmd) | [`fig_08_kvalita.R`](analyzy/scripts/fig_08_kvalita.R) |
| tabulka 8.3, oddíl 8.5 | [`kap8_dopad_vsechna.csv`](vystupy/tabulky/kap8_dopad_vsechna.csv), [`kap8_dopad_vsechna_cisla.csv`](vystupy/tabulky/kap8_dopad_vsechna_cisla.csv) | [`42_dopad_vsechna_reseni.R`](analyzy/scripts/42_dopad_vsechna_reseni.R) |  |
| tabulka 8.4, obrázek 8.2 | [`kap8_predikce_cisla.csv`](vystupy/tabulky/kap8_predikce_cisla.csv) | [`29_predikce_offline.py`](analyzy/scripts/29_predikce_offline.py) | [`fig_08_predikce.R`](analyzy/scripts/fig_08_predikce.R) |
| oddíl 8.6, úspěch a neúspěch bez rozlišení trvání | [`kap8_uspech_neuspech_cisla.csv`](vystupy/tabulky/kap8_uspech_neuspech_cisla.csv) | [`48_uspech_neuspech.py`](analyzy/scripts/48_uspech_neuspech.py) |  |
| obrázek C.1 | [`kap6_konfuzni_matice.csv`](vystupy/tabulky/kap6_konfuzni_matice.csv) | [`20_kodovani_llm.qmd`](analyzy/notebooks/20_kodovani_llm.qmd) | [`fig_06_shoda.R`](analyzy/scripts/fig_06_shoda.R) |
| tabulka C.1, obrázek 4.1 | [`priloha_c_cisla.csv`](vystupy/tabulky/priloha_c_cisla.csv) | [`17_priloha_c.py`](analyzy/scripts/17_priloha_c.py) | [`fig_04_casova_osa.R`](analyzy/scripts/fig_04_casova_osa.R) |
| tabulka C.3 | [`kap7_k2_shoda_cisla.csv`](vystupy/tabulky/kap7_k2_shoda_cisla.csv) | [`30_ai_vs_ucitel.qmd`](analyzy/notebooks/30_ai_vs_ucitel.qmd) |  |
| tabulka C.4 | [`kap8_kvalita_cisla.csv`](vystupy/tabulky/kap8_kvalita_cisla.csv), [`kap8_segmenty.csv`](vystupy/tabulky/kap8_segmenty.csv) | [`40_kvalita.qmd`](analyzy/notebooks/40_kvalita.qmd) |  |
| tabulka C.5 | [`kap8_reseni_dopad.csv`](vystupy/tabulky/kap8_reseni_dopad.csv) | [`40_kvalita.qmd`](analyzy/notebooks/40_kvalita.qmd) |  |
| tabulka C.6 | [`kap8_predikce_vysledky.csv`](vystupy/tabulky/kap8_predikce_vysledky.csv) | [`29_predikce_offline.py`](analyzy/scripts/29_predikce_offline.py) |  |

Hranici délky, výběr kazuistik, délku řešení a domyšlené konce z veřejných dat spočítat nejde, protože texty kazuistik v repozitáři nejsou.
