#!/usr/bin/env Rscript
# Shoda anotátorek první etapy zvlášť u každého řešení a dvě otázky k ní (oddíly 6.3 a 6.4, tabulka v příloze C.2).
# Vstup: data/processed/anotace_long_k1.csv, srovnani_k1_llm.csv. Výstup: vystupy/tabulky/kap6_shoda_reseni.csv, kap6_shoda_reseni_cisla.csv.
# Krippendorffovo alfa (nominální, je řešení v kazuistice / není) na kazuistikách kódovaných aspoň dvěma anotátorkami,
# všechna uvedená řešení. Interval: převzorkování kazuistik (2 000 opakování, seed 20261225).
suppressPackageStartupMessages(library(irr))
# složka skriptu: z příkazové řádky (Rscript) i z tlačítka Source v RStudiu
ZDE <- c(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "analyzy/scripts", ".")
ZDE <- ZDE[file.exists(file.path(ZDE, "k1_kody.R"))][1]
source(file.path(ZDE, "k1_kody.R"), encoding = "UTF-8")
a <- read.csv(PROC("anotace_long_k1.csv"), encoding = "UTF-8", colClasses = "character"); a <- a[a$dimenze == "reseni" & !is.na(a$case_uid) & a$case_uid != "", ]
a$h <- tolower(trimws(a$hodnota)); a$h[a$h == "spolupráce s odbonríky"] <- "spolupráce s odborníky"; a <- a[!(a$h %in% VYRAZENO), ]
S <- split(a$h, list(a$case_uid, a$anotator), drop = TRUE); id <- do.call(rbind, strsplit(names(S), "\\.")); S <- lapply(S, unique)
u <- names(which(table(id[, 1]) >= 2)); an <- sort(unique(id[, 2]))
mat <- function(k) { M <- matrix(NA, length(an), length(u), dimnames = list(an, u)); for (i in which(id[, 1] %in% u)) M[id[i, 2], id[i, 1]] <- as.integer(any(S[[i]] %in% k)); M }
alfa <- function(M) suppressWarnings(kripp.alpha(M, "nominal")$value)
set.seed(20261225); I <- replicate(2000, sample.int(length(u), replace = TRUE))
T <- do.call(rbind, lapply(c(as.list(RESENI), list(VZTAH, DONUC)), function(k) { M <- mat(k)
  q <- quantile(apply(I, 2, function(i) alfa(M[, i])), c(.025, .975), na.rm = TRUE)
  data.frame(reseni = if (length(k) == 1) k else if (identical(k, VZTAH)) "kterékoli vztahové" else "kterékoli donucovací",
             podil_kodu = mean(M, na.rm = TRUE), alfa = alfa(M), lo = q[[1]], hi = q[[2]]) }))
T[-1] <- lapply(T[-1], round, 4); T <- T[order(-T$alfa), ]; write.csv(T, TAB("kap6_shoda_reseni.csv"), row.names = FALSE, fileEncoding = "UTF-8"); print(T, row.names = FALSE)
m <- list(n_kazuistik = length(u), n_anotatorek = length(an))
# Je rozhovor nejčastější u každé anotátorky?
for (x in an) { s <- S[id[, 2] == x]; p <- sapply(RESENI, function(r) mean(vapply(s, function(v) r %in% v, logical(1)))); m[[paste0("rozhovor_podil_", x)]] <- round(p[["rozhovor"]], 4)
  m[[paste0("nejcastejsi_", x)]] <- names(which.max(p)) }
# Jediné řešení jedné anotátorky: mají ho ostatní mezi svými? Průměr přes uspořádané dvojice v kazuistice, kazuistiky váží stejně
r <- sapply(u, function(c) { w <- S[id[, 1] == c]; h <- c(); for (i in seq_along(w)) if (length(w[[i]]) == 1) for (j in seq_along(w)[-i]) h <- c(h, w[[i]] %in% w[[j]]); if (length(h)) mean(h) else NA })
# kolik kategorií uvádí ten druhý, tedy jak snadno se jediné řešení mezi jeho kategorie trefí
kd <- unlist(lapply(u, function(c) { w <- S[id[, 1] == c]; unlist(lapply(seq_along(w), function(i) if (length(w[[i]]) == 1) lengths(w[-i]))) })); m$jedine_prumer_kategorii_druhe <- round(mean(kd), 4)
m$jedine_n_kazuistik <- sum(!is.na(r)); m$jedine_mezi_ostatnimi <- round(mean(r, na.rm = TRUE), 4)
bo <- function(x) quantile(replicate(2000, mean(sample(x, replace = TRUE))), c(.025, .975)); x <- r[!is.na(r)]; q <- bo(x)
m$jedine_mezi_ostatnimi_lo <- round(q[[1]], 4); m$jedine_mezi_ostatnimi_hi <- round(q[[2]], 4)
# Totéž u modelu ve srovnávacím vzorku Studie 2: má lidské (jediné) řešení mezi svými, tedy jako hlavní nebo další?
s <- read.csv(PROC("srovnani_k1_llm.csv"), encoding = "UTF-8", colClasses = "character"); s <- s[!is.na(s$solutions_annotated) & s$solutions_annotated != "", ]
cisti <- function(v) { v <- tolower(trimws(v)); v[v == "spolupráce s odbonríky"] <- "spolupráce s odborníky"; v }
mm <- mapply(function(h, a, b) cisti(h) %in% cisti(c(a, strsplit(b, "[;,]")[[1]])), s$solutions_annotated, s$main_category, s$secondary_categories); q <- bo(mm)
# Kolikrát by každé řešení vyšlo jako hlavní, kdyby tytéž kazuistiky kódoval jen člověk, nebo jen model
for (r0 in RESENI) { m[[paste0("hlavni_clovek:", r0)]] <- sum(cisti(s$solutions_annotated) == r0); m[[paste0("hlavni_model:", r0)]] <- sum(cisti(s$main_category) == r0) }
m$model_prumer_kategorii <- round(mean(mapply(function(a, b) length(setdiff(unique(cisti(c(a, strsplit(ifelse(is.na(b), "", b), "[;,]")[[1]]))), c("", "na"))), s$main_category, s$secondary_categories)), 4); m$model_n_kazuistik <- length(mm); m$model_mezi_vsemi <- round(mean(mm), 4); m$model_mezi_vsemi_lo <- round(q[[1]], 4); m$model_mezi_vsemi_hi <- round(q[[2]], 4)
o <- sapply(u, function(c) { w <- S[id[, 1] == c]; w <- w[lengths(w) == 1]; if (length(w) < 2) NA else mean(utils::combn(length(w), 2, function(i) w[[i[1]]] == w[[i[2]]])) })
m$obe_jedine_n_kazuistik <- sum(!is.na(o)); m$obe_jedine_shoda <- round(mean(o, na.rm = TRUE), 4)
for (i in seq_len(nrow(T))) for (k in c("alfa", "lo", "hi")) m[[paste0(k, ":", T$reseni[i])]] <- T[i, k]
zapis(m, "kap6_shoda_reseni_cisla.csv", "44_shoda_reseni.R")
