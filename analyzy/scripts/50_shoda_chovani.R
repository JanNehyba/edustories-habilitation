#!/usr/bin/env Rscript
# Které typy chování anotátorky první etapy rozlišovaly spolehlivě, které kategorie zaměňovaly, jak se jejich kód dopadu shodl
# s označením pisatele a která řešení jsou u kterého chování výrazně častější (oddíly 5.3 a 5.4, tabulka C.2).
# Vstup: data/processed/anotace_long_k1.csv, k1_rez_ids.csv, k1_vypravec.csv. Výstup: vystupy/tabulky/kap6_shoda_chovani.csv, kap5_typy_cisla.csv.
# Krippendorffovo alfa stejně jako v 44_shoda_reseni.R: u každé kategorie zvlášť (uvedena / neuvedena), všechny uvedené kategorie, převzorkování kazuistik.
# Záměna = u téže kazuistiky uvedla jedna anotátorka jen první kategorii z dvojice a jiná jen druhou.
# Podíly jako v obrázku 5.4: ze všech kazuistik s daným chováním, i když u nich řešení chybí.
# Velký rozdíl = podíl řešení u daného chování se od podílu u všech kazuistik liší aspoň o 15 procentních bodů (chování s aspoň 50 kazuistikami).
suppressPackageStartupMessages(library(irr))
# složka skriptu: z příkazové řádky (Rscript) i z tlačítka Source v RStudiu
ZDE <- c(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "analyzy/scripts", ".")
ZDE <- ZDE[file.exists(file.path(ZDE, "k1_kody.R"))][1]
source(file.path(ZDE, "k1_kody.R"), encoding = "UTF-8")
a <- read.csv(PROC("anotace_long_k1.csv"), encoding = "UTF-8", colClasses = "character"); a <- a[!is.na(a$case_uid) & a$case_uid != "", ]
a$h <- tolower(trimws(a$hodnota)); a$h[a$h == "spolupráce s odbonríky"] <- "spolupráce s odborníky"; a <- a[!(a$h %in% VYRAZENO), ]
sada <- function(dim) { b <- a[a$dimenze == dim, ]; S <- lapply(split(b$h, list(b$case_uid, b$anotator), drop = TRUE), unique); id <- do.call(rbind, strsplit(names(S), "\\."))
  u <- names(which(table(id[, 1]) >= 2)); list(S = S, id = id, u = u, an = sort(unique(id[, 2]))) }
alfa <- function(M) suppressWarnings(kripp.alpha(M, "nominal")$value)
mat <- function(z, k) { M <- matrix(NA, length(z$an), length(z$u), dimnames = list(z$an, z$u)); for (i in which(z$id[, 1] %in% z$u)) M[z$id[i, 2], z$id[i, 1]] <- as.integer(k %in% z$S[[i]]); M }
C <- sada("chovani"); R <- sada("reseni"); m <- list(n_chovani = length(C$u), n_reseni = length(R$u), n_reseni_vsech_pet = sum(table(R$id[R$id[, 1] %in% R$u, 1]) == 5))
kat <- setdiff(names(which(table(a$h[a$dimenze == "chovani"]) >= 20)), VYRAZENO); set.seed(20261225); I <- replicate(2000, sample.int(length(C$u), replace = TRUE))
T <- do.call(rbind, lapply(kat, function(k) { M <- mat(C, k); q <- quantile(apply(I, 2, function(i) alfa(M[, i])), c(.025, .975), na.rm = TRUE); data.frame(chovani = k, podil_kodu = mean(M, na.rm = TRUE), alfa = alfa(M), lo = q[[1]], hi = q[[2]]) }))
T[-1] <- lapply(T[-1], round, 4); T <- T[order(-T$alfa), ]; write.csv(T, TAB("kap6_shoda_chovani.csv"), row.names = FALSE, fileEncoding = "UTF-8"); print(T, row.names = FALSE)
for (i in seq_len(nrow(T))) for (k in c("alfa", "lo", "hi")) m[[paste0(k, ":", T$chovani[i])]] <- T[i, k]
zameny <- function(z) { v <- unlist(lapply(z$u, function(c) { w <- z$S[z$id[, 1] == c]; p <- character(0); for (i in seq_along(w)) for (j in seq_along(w)) if (i != j) for (x in setdiff(w[[i]], w[[j]])) for (y in setdiff(w[[j]], w[[i]])) p <- c(p, paste(sort(c(x, y)), collapse = " + ")); unique(p) })); sort(table(v), decreasing = TRUE) }
zr <- zameny(R); zc <- zameny(C); for (k in names(zr)[1:8]) m[[paste0("zamena_reseni:", k)]] <- zr[[k]]; for (k in names(zc)[1:8]) m[[paste0("zamena_chovani:", k)]] <- zc[[k]]
m[["zamena_reseni:dohoda + rozhovor"]] <- if ("dohoda + rozhovor" %in% names(zr)) zr[["dohoda + rozhovor"]] else 0
# Označení pisatele a kód dopadu od anotátorky: jen kazuistiky s jediným kódem dopadu
k <- read.csv(PROC("k1_rez_ids.csv"), encoding = "UTF-8", colClasses = "character"); v <- read.csv(PROC("k1_vypravec.csv"), encoding = "UTF-8", colClasses = c(mat_id = "character"))
d <- merge(k, v, by = "mat_id"); D <- lapply(strsplit(tolower(ifelse(is.na(d$implications_annotated), "", d$implications_annotated)), "[;,]"), function(x) setdiff(unique(sub("částěčný", "částečný", trimws(x))), c("", "-", "?", "(zvolit)")))
j <- lengths(D) == 1 & d$oznaceni %in% c("uspech", "neuspech"); x <- unlist(D[j]); o <- d$oznaceni[j]
for (q in c("uspech", "neuspech")) { m[[paste0("oznaceni_n_", q)]] <- sum(o == q); for (h in sort(unique(x))) { m[[paste0("oznaceni_", q, ":", h)]] <- sum(o == q & x == h); m[[paste0("oznaceni_podil_", q, ":", h)]] <- round(mean(x[o == q] == h), 4) } }
m$neuspech_aspon_castecny_n <- sum(o == "neuspech" & x != "neúspěch"); m$neuspech_aspon_castecny_podil <- round(mean(x[o == "neuspech"] != "neúspěch"), 4)
# Velké rozdíly řešení podle chování; totéž u každé z pěti anotátorek
z <- d; z$R <- kody(z$solutions_annotated); z$CH <- kody(z$problems_annotated); p0 <- sapply(RESENI, function(r) mean(ano(z$R, r))); for (r in RESENI) m[[paste0("vsechny:", r)]] <- round(p0[[r]], 4); vel <- character(0)
A5 <- merge(aggregate(h ~ case_uid + anotator, a[a$dimenze == "chovani", ], function(x) paste(unique(x), collapse = ";")), aggregate(h ~ case_uid + anotator, a[a$dimenze == "reseni", ], function(x) paste(unique(x), collapse = ";")), by = c("case_uid", "anotator"))
ma <- function(s, k) vapply(strsplit(s, ";"), function(v) k %in% v, TRUE)
for (c in kat) { i <- ano(z$CH, c); if (sum(i) < 50) next; for (r in RESENI) { p <- mean(ano(z$R[i], r)); if (abs(p - p0[[r]]) < .15) next
  s <- sapply(sort(unique(A5$anotator)), function(w) { q <- A5[A5$anotator == w, ]; mean(ma(q$h.y[ma(q$h.x, c)], r)) - mean(ma(q$h.y, r)) })
  m[[paste0("velky:", c, " / ", r)]] <- round(p, 4); m[[paste0("velky_stejny_smer:", c, " / ", r)]] <- sum(sign(s) == sign(p - p0[[r]]), na.rm = TRUE); m[[paste0("velky_n:", c)]] <- sum(i) } }
for (c in c("verbální agrese", "fyzická agrese", "lhaní a podvody", "nevěnování se výuce/nepozornost při výuce", "neverbální narušování výuky", "verbální narušování výuky", "neplnění školních povinností/nepřipravenost na výuku")) { i <- ano(z$CH, c)
  m[[paste0("nejvetsi_rozdil:", c)]] <- round(max(abs(sapply(RESENI, function(r) mean(ano(z$R[i], r)) - p0[[r]]))), 4) }
names(m) <- gsub(",", "", names(m)); zapis(m, "kap5_typy_cisla.csv", "50_shoda_chovani.R")
