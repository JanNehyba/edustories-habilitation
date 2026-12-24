# Jak ověřit výsledky knihy

## Bez instalace

Otevřete report podle kapitoly: Studie 1 (`10_korpus.html`), Studie 2
(`20_kodovani_llm.html`), Studie 3 (`30_ai_vs_ucitel.html`) nebo Studie 4
(`40_kvalita.html`) ve složce `vystupy/reporty/`.
Výsledkové tabulky leží ve `vystupy/tabulky/`; název metriky, její hodnota,
zdrojový skript a otisk vstupu spojují číslo s výpočtem. Při přepočtu se
porovnávají hodnoty; otisk vstupního souboru se může lišit i u obsahově
shodného souboru (například podle konců řádků).

## Která tabulka a obrázek knihy je v kterém souboru

Tabulky s čísly leží ve `vystupy/tabulky/`, kód obrázků v `analyzy/scripts/`.

| V knize | Přesná čísla | Kód obrázku |
|---|---|---|
| tabulky 5.1 a 5.2 | `kap5_korpus_cisla.csv` | |
| obrázek 5.1 | `kap5_vek_rozdeleni.csv` | `fig_05_hloubka.R` |
| obrázek 5.2 | `kap5_k1_kategorie.csv` | `fig_05_hloubka.R` |
| obrázek 5.3 | `kap5_k1_kategorie.csv` | `fig_05_korpus.R` |
| obrázek 5.4 | `kap5_kovyskyt.csv` | `fig_05_hloubka.R` |
| obrázek 5.5 | `kap5_dopad_podle_reseni.csv` | `fig_05_hloubka.R` |
| obrázek 5.6 | `kap5_toky.csv` (výpočet `36_toky_k1.py`) | `fig_05_toky.R` |
| tabulky 6.1 a 6.2 | `kap6_kodovani_cisla.csv` | |
| obrázek 6.1 | `kap6_shoda_kategorie.csv` | `fig_06_shoda.R` |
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

Obrázek 2.1 (`fig_02_prostor.R`) je výklad, ne výpočet. Obrázek 4.1
(`fig_04_casova_osa.R`) vychází z období v tabulce C.1.

## Vlastní přepočet

Postup a závislosti uvádí [README.md](README.md). Spusťte `python reproduce.py`.
Verze balíčků R jsou v `analyzy/renv.lock`, verze balíčků Pythonu pro přípravu
dat v `analyzy/requirements-lock.txt`. Dvě veřejné vstupní tabulky Studií 2 a 3
vytváří ze syrových dat skript `analyzy/scripts/31_verejne_vstupy.R`.
Skript nevyžaduje původní texty ani API klíč, kontroluje všechny čtyři studie
a skončí chybou, pokud výsledky neodpovídají přibaleným manifestům.

## Co srovnávat

- Studie 2: archivní řádky, úplné dvojice a retrospektivní soubor bez překryvů jsou odlišné analýzy.
- Studie 3: rozlišujte prázdná hodnocení od chybějících řádků exportu; doplňkový model pracuje s úplnými dvojicemi.
- Studie 4: rozlišujte plný překryv, primární soubor bez projednaných případů a případy oběma označené jako plné.
- Predikce: neplatná odpověď je selhání, nikoli důvod vyřadit případ. Lidské čtení popsaného výstupu není totožná úloha.
- Párové intervaly rozdílů modelů zahrnují nulu; to samo nedokazuje ekvivalenci.

Přepočet statistik neověřuje pravdivost vyprávění ani správnost původní
anotace. Historické kontrolní souhrny jsou dokumentační vstupy. Původní texty,
interní kontrolní seznamy a klíče k identitám nejsou součástí tohoto balíčku.
