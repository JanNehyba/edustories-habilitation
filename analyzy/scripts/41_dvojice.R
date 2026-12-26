#!/usr/bin/env Rscript
# Čím se liší zvládnutá a nezvládnutá situace zapsaná v témže souboru (oddíl 5.6, tabulka 5.4).
# Vstup: data/processed/k1_rez_ids.csv, k1_vypravec.csv (40_vypravec_data.py), anotace_long_k1.csv (kdo kódoval).
# Výstup: vystupy/tabulky/kap5_dvojice.csv, kap5_dvojice_cisla.csv. Spuštění: Rscript analyzy/scripts/41_dvojice.R
# Zvládnutá / nezvládnutá = označení pisatele podle části šablony, ne kód dopadu. Rozdíl u každého řešení: přesný McNemarův test
# (binomický na neshodných dvojicích), opravený na počet řešení Holmem. Interval rozdílu: Waldův pro párové podíly.
suppressPackageStartupMessages(library(survival))
# složka skriptu: z příkazové řádky (Rscript) i z tlačítka Source v RStudiu
ZDE <- c(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "analyzy/scripts", ".")
ZDE <- ZDE[file.exists(file.path(ZDE, "k1_kody.R"))][1]
source(file.path(ZDE, "k1_kody.R"), encoding = "UTF-8")
d <- nacti_k1(); d <- d[!is.na(d$dvojice), ]
d <- d[d$dvojice %in% names(which(table(d$dvojice) == 2)), ]; d <- d[order(d$dvojice, d$oznaceni != "uspech"), ]
U <- d[d$oznaceni == "uspech", ]; N <- d[d$oznaceni == "neuspech", ]; stopifnot(all(U$dvojice == N$dvojice)); n <- nrow(U)
srovnej <- function(k, u = U, ne = N) {
  a <- ano(u$R, k); b <- ano(ne$R, k); x <- sum(a & !b); y <- sum(!a & b); m <- length(a); r <- (x - y) / m
  se <- sqrt(x + y - (x - y)^2 / m) / m
  c(uspech = mean(a), neuspech = mean(b), jen_uspech = x, jen_neuspech = y, rozdil = r, lo = r - 1.96 * se, hi = r + 1.96 * se,
    p = if (x + y) binom.test(x, x + y)$p.value else 1) }
T <- as.data.frame(t(sapply(RESENI, srovnej))); T$p_holm <- p.adjust(T$p, "holm"); T <- cbind(reseni = rownames(T), n_dvojic = n, T)
T <- T[order(-T$rozdil), ]; Q <- T; num <- sapply(Q, is.numeric); Q[num] <- lapply(Q[num], round, 4); Q$p <- signif(T$p, 3); Q$p_holm <- signif(T$p_holm, 3)
write.csv(Q, TAB("kap5_dvojice.csv"), row.names = FALSE, fileEncoding = "UTF-8"); print(Q[, c(1, 3, 4, 7:11)], row.names = FALSE)
m <- list(n_dvojic = n, reseni_po_holmovi_pod_005 = sum(T$p_holm < .05))
sk <- function(nazev, k, u = U, ne = N) { s <- srovnej(k, u, ne); m[[paste0(nazev, "_uspech")]] <<- round(s[["uspech"]], 4)
  m[[paste0(nazev, "_neuspech")]] <<- round(s[["neuspech"]], 4); m[[paste0(nazev, "_p")]] <<- signif(s[["p"]], 3) }
sk("vztahova", VZTAH); sk("vztahova_bez_rozhovoru", setdiff(VZTAH, "rozhovor")); sk("donucovaci", DONUC)
sk("donucovaci_bez_nepripustnych", c("(kázeňské) tresty", "přemístění žáka"))
bez <- !(ano(U$R, c("nerespektující komunikace", "fyzické zakročení")) | ano(N$R, c("nerespektující komunikace", "fyzické zakročení")))
m$n_bez_nepripustnych <- sum(bez); sk("vztahova_bez_nepripustnych_dvojic", VZTAH, U[bez, ], N[bez, ])
sk("tresty_premisteni_bez_nepripustnych_dvojic", c("(kázeňské) tresty", "přemístění žáka"), U[bez, ], N[bez, ])
# Co se přidává k rozhovoru a ke vztahovému řešení: podíly v situacích, které je mají, a párový test ve dvojicích, kde ho mají obě
for (z in c("rozhovor", "vztahova")) { k0 <- if (z == "rozhovor") "rozhovor" else VZTAH; u1 <- ano(U$R, k0); n1 <- ano(N$R, k0); ob <- u1 & n1
  m[[paste0("n_uspech_s_", z)]] <- sum(u1); m[[paste0("n_neuspech_s_", z)]] <- sum(n1); m[[paste0("n_dvojic_obe_s_", z)]] <- sum(ob)
  for (q in list(c("dohoda", "dohoda"), c("kolektiv", "práce s kolektivem"), c("podpora", "podpora"), c("odbornici", "spolupráce s odborníky"), c("nerespektujici", "nerespektující komunikace"), c("donucovaci", NA))) {
    k <- if (is.na(q[2])) DONUC else q[2]; w <- paste0(z, "_a_", q[1]); m[[paste0(w, "_uspech")]] <- round(mean(ano(U$R[u1], k)), 4); m[[paste0(w, "_neuspech")]] <- round(mean(ano(N$R[n1], k)), 4)
    s0 <- srovnej(k, U[ob, ], N[ob, ]); m[[paste0(w, "_dvojice_rozdil")]] <- round(s0[["rozdil"]], 4); m[[paste0(w, "_dvojice_p")]] <- signif(s0[["p"]], 3) } }
# Podmíněná logistická regrese v dvojici: vztahové a donucovací řešení společně, k tomu typ chování (aspoň 50 kazuistik) a kdo kódoval
a1 <- read.csv(PROC("anotace_long_k1.csv"), encoding = "UTF-8", colClasses = "character"); a1 <- a1[order(a1$anotator), ]
d$anot <- a1$anotator[match(d$case_uid, a1$case_uid)]; d$anot[is.na(d$anot)] <- "neuvedeno"
CHV <- names(which(table(unlist(d$CH)) >= 50)); X <- sapply(CHV, function(k) as.integer(ano(d$CH, k))); colnames(X) <- paste0("ch", seq_along(CHV))
D <- data.frame(y = as.integer(d$oznaceni == "uspech"), dvojice = d$dvojice, anot = d$anot, vz = as.integer(ano(d$R, VZTAH)), don = as.integer(ano(d$R, DONUC)), X)
f <- as.formula(paste("y ~ vz + don +", paste(colnames(X), collapse = "+"), "+ anot + strata(dvojice)"))
s <- summary(suppressWarnings(clogit(f, data = D)))
for (v in c("vz", "don")) { z <- s$conf.int[v, ]; q <- c(vz = "vztahova", don = "donucovaci")[[v]]
  m[[paste0("clogit_or_", q)]] <- round(z[["exp(coef)"]], 2); m[[paste0("clogit_lo_", q)]] <- round(z[["lower .95"]], 2)
  m[[paste0("clogit_hi_", q)]] <- round(z[["upper .95"]], 2) }
m$clogit_n_typu_chovani <- length(CHV)
for (i in seq_len(nrow(T))) for (k in c("uspech", "neuspech", "rozdil", "lo", "hi")) m[[paste0(k, ":", T$reseni[i])]] <- round(T[i, k], 4)
for (i in seq_len(nrow(T))) m[[paste0("p_holm:", T$reseni[i])]] <- signif(T$p_holm[i], 3)
zapis(m, "kap5_dvojice_cisla.csv", "41_dvojice.R")
