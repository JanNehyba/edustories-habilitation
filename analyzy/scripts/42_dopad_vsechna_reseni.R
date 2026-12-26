#!/usr/bin/env Rscript
# Potvrzuje nezávislé posouzení dopadu to, co ukázala Studie 1? Všechna uvedená řešení, dopad z třetí etapy (oddíl 8.5, tabulka 8.3).
# Vstup: data/processed/k1_k3_pary.csv (25_k1_k3_parovani.py). Výstup: vystupy/tabulky/kap8_dopad_vsechna.csv, kap8_dopad_vsechna_cisla.csv.
# Řešení určila první etapa (všechna uvedená, stejně jako ve Studii 1), dopad posoudila ve třetí etapě A12, která kódy první etapy neznala.
# Vhodnost (1 až 4) posoudila rovněž A12. Intervaly: převzorkování kazuistik (2 000 opakování, seed 20261225). Skupiny: jen vztahová, obojí, jen donucovací řešení.
# složka skriptu: z příkazové řádky (Rscript) i z tlačítka Source v RStudiu
ZDE <- c(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "analyzy/scripts", ".")
ZDE <- ZDE[file.exists(file.path(ZDE, "k1_kody.R"))][1]
source(file.path(ZDE, "k1_kody.R"), encoding = "UTF-8")
k <- read.csv(PROC("k1_k3_pary.csv"), encoding = "UTF-8", colClasses = "character", na.strings = c("NA", ""))
k$R <- kody(k$k1_reseni_vse); k <- k[lengths(k$R) > 0 & !is.na(k$k3_dopad_A12), ]
D <- k$k3_dopad_A12 == "Dlouhodobý úspěch"; Z <- k$k3_dopad_A12 == "Neúspěch"; D1 <- k$k1_dopad3 == "Dlouhodobý úspěch"
VH <- suppressWarnings(as.numeric(k$k3_vhodnost_A12))
set.seed(20261225); I <- replicate(2000, sample.int(nrow(k), replace = TRUE))
ci <- function(z, y) quantile(apply(I, 2, function(i) mean(y[i][z[i]])), c(.025, .975), na.rm = TRUE)
rad <- function(nazev, z) { q <- ci(z, D); data.frame(reseni = nazev, n = sum(z), dlouhodoby = mean(D[z]), lo = q[[1]], hi = q[[2]],
  neuspech = mean(Z[z]), dlouhodoby_1etapa = mean(D1[z], na.rm = TRUE), vhodnost = mean(VH[z], na.rm = TRUE), vhodnost_n = sum(!is.na(VH[z]))) }
T <- do.call(rbind, lapply(RESENI, function(r) rad(r, ano(k$R, r)))); T <- T[order(-T$dlouhodoby), ]
vz <- ano(k$R, VZTAH); don <- ano(k$R, DONUC); nep <- ano(k$R, c("nerespektující komunikace", "fyzické zakročení"))
S <- list(jen_vztahova = vz & !don, oboji = vz & don, jen_donucovaci = don & !vz, ani_jedno = !vz & !don, jen_donucovaci_bez_nepripustnych = don & !vz & !nep)
G <- do.call(rbind, lapply(names(S), function(s) rad(s, S[[s]])))
A <- rbind(T, G); num <- sapply(A, is.numeric); A[num] <- lapply(A[num], round, 4)
write.csv(A, TAB("kap8_dopad_vsechna.csv"), row.names = FALSE, fileEncoding = "UTF-8"); print(A, row.names = FALSE)
m <- list(n = nrow(k))
for (s in names(S)) { m[[paste0("n_", s)]] <- sum(S[[s]]); m[[paste0("dlouhodoby_", s)]] <- round(mean(D[S[[s]]]), 4); m[[paste0("neuspech_", s)]] <- round(mean(Z[S[[s]]]), 4) }
rd <- function(a, b, y) { q <- quantile(apply(I, 2, function(i) mean(y[i][a[i]]) - mean(y[i][b[i]])), c(.025, .975)); c(mean(y[a]) - mean(y[b]), q) }
q <- rd(S$jen_vztahova, S$jen_donucovaci, D); m$rozdil_vztahova_donucovaci <- round(q[[1]], 4); m$rozdil_lo <- round(q[[2]], 4); m$rozdil_hi <- round(q[[3]], 4)
q <- rd(S$jen_vztahova, S$jen_donucovaci_bez_nepripustnych, D); m$rozdil_bez_nepripustnych <- round(q[[1]], 4); m$rozdil_bez_nepripustnych_lo <- round(q[[2]], 4); m$rozdil_bez_nepripustnych_hi <- round(q[[3]], 4)
# celková síla souvislosti: Cramérovo V pro tři skupiny z dolní části tabulky 8.3 a tři stupně dopadu
sk <- ifelse(S$jen_vztahova, "vztahova", ifelse(S$oboji, "oboji", ifelse(S$jen_donucovaci, "donucovaci", NA))); ct <- table(sk, k$k3_dopad_A12)
m$cramer_v_skupiny <- round(sqrt(unname(chisq.test(ct)$statistic) / (sum(ct) * (min(dim(ct)) - 1))), 4); m$cramer_v_n <- sum(ct)
for (i in seq_len(nrow(A))) for (k in c("n", "dlouhodoby", "lo", "hi", "neuspech", "vhodnost")) m[[paste0(k, ":", A$reseni[i])]] <- A[i, k]
zapis(m, "kap8_dopad_vsechna_cisla.csv", "42_dopad_vsechna_reseni.R")
