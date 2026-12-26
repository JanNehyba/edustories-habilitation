#!/usr/bin/env Rscript
# Nevznikl rozdíl zvládnutých a nezvládnutých situací jen tím, že anotátorky viděly označení pisatele? (oddíl 5.6)
# Vstup: data/processed/srovnani_k1_llm.csv (kódy gpt-4o ze Studie 2, model dostal jen text řešení, označení ne), k1_rez_ids.csv, k1_vypravec.csv.
# Výstup: vystupy/tabulky/kap5_model_oznaceni_cisla.csv. Podíl kazuistik, v nichž model uvedl (jako hlavní nebo další kategorii) aspoň jedno
# vztahové nebo donucovací řešení, zvlášť u situací, které pisatel označil za zvládnuté a za nezvládnuté. Fisherův přesný test.
# složka skriptu: z příkazové řádky (Rscript) i z tlačítka Source v RStudiu
ZDE <- c(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "analyzy/scripts", ".")
ZDE <- ZDE[file.exists(file.path(ZDE, "k1_kody.R"))][1]
source(file.path(ZDE, "k1_kody.R"), encoding = "UTF-8")
s <- read.csv(PROC("srovnani_k1_llm.csv"), encoding = "UTF-8", colClasses = "character"); s <- s[!is.na(s$solutions_annotated) & s$solutions_annotated != "", ]
v <- read.csv(PROC("k1_vypravec.csv"), encoding = "UTF-8", colClasses = c(mat_id = "character")); s$oznaceni <- v$oznaceni[match(s$id, v$mat_id)]
s <- s[!is.na(s$oznaceni) & s$oznaceni != "", ]; s$M <- kody(paste(s$main_category, ifelse(is.na(s$secondary_categories), "", s$secondary_categories), sep = ","))
u <- s$oznaceni == "uspech"; m <- list(n = nrow(s), n_zvladnute = sum(u), n_nezvladnute = sum(!u))
for (q in list(list("vztahova", VZTAH), list("donucovaci", DONUC), list("kolektiv", "práce s kolektivem"), list("dohoda", "dohoda"), list("nerespektujici", "nerespektující komunikace"))) { z <- ano(s$M, q[[2]])
  m[[paste0(q[[1]], "_zvladnute")]] <- round(mean(z[u]), 4); m[[paste0(q[[1]], "_nezvladnute")]] <- round(mean(z[!u]), 4); m[[paste0(q[[1]], "_p")]] <- signif(fisher.test(table(z, u))$p.value, 3) }
zapis(m, "kap5_model_oznaceni_cisla.csv", "47_model_bez_oznaceni.R")
