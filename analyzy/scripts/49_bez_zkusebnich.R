#!/usr/bin/env Rscript
# Změní se výsledek Studie 3, když se vynechají kazuistiky, které anotátorky znaly už ze zkušebního kódování? (oddíly 7.2 a 7.4)
# Vstup (jen čtení): data/processed/kap7_hodnoceni_pseudo.csv, anotace_pokryti.csv (sloupce k2_setkani10_04_25 a k2_anotace40_04_25), id_crosswalk.csv.
# Výstup: vystupy/tabulky/kap7_bez_zkusebnich_cisla.csv. Rozdíl učitel − AI ze stejného smíšeného modelu jako v tabulce 7.1 (sloupec Reseni_gen_AI má po opravě štítků hodnotu 1 u učitelského řešení).
# složka skriptu: z příkazové řádky (Rscript) i z tlačítka Source v RStudiu
ZDE <- c(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "analyzy/scripts", ".")
ZDE <- ZDE[file.exists(file.path(ZDE, "k1_kody.R"))][1]
source(file.path(ZDE, "k1_kody.R"), encoding = "UTF-8")
suppressPackageStartupMessages(library(lme4))
h <- read.csv(PROC("kap7_hodnoceni_pseudo.csv"), encoding = "UTF-8"); p <- read.csv(PROC("anotace_pokryti.csv"), encoding = "UTF-8"); x <- read.csv(PROC("id_crosswalk.csv"), encoding = "UTF-8")
zk <- p$case_uid[p$k2_setkani10_04_25 != 0 | p$k2_anotace40_04_25 != 0]; ids <- intersect(unique(h$Id), x$mat_id[x$case_uid %in% zk])
m <- list(n_zkusebnich_celkem = length(zk), n_zkusebnich_ve_vzorku = length(ids), n_bez_zkusebnich = length(setdiff(unique(h$Id), ids)))
Q <- c(vhodnost = "vhodna", rp = "reaktivni", hb = "humanisticky", ss = "systemove")
for (k in names(Q)) for (co in c("vse", "bez")) { d <- h[grepl(Q[[k]], h$Otazka) & (co == "vse" | !h$Id %in% ids), ]; g <- lmer(Hodnoceni ~ Reseni_gen_AI + (1 | Id) + (1 | anotator_name), data = d, REML = FALSE)
  m[[paste0("rozdil_", k, "_", co)]] <- round(fixef(g)[["Reseni_gen_AI"]], 4) }
zapis(m, "kap7_bez_zkusebnich_cisla.csv", "49_bez_zkusebnich.R")
