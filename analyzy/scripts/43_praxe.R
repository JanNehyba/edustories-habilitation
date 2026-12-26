#!/usr/bin/env Rscript
# Řeší náročné situace zkušení jinak než začínající? Řešení podle délky praxe vypravěče a podle věku žáka (oddíl 5.4, tabulka 5.3).
# Vstup: data/processed/k1_rez_ids.csv, k1_vypravec.csv. Výstup: vystupy/tabulky/kap5_praxe.csv, kap5_praxe_cisla.csv.
# Pásma praxe: do 5, 6 až 20 a nad 20 let. Test u každého řešení: logistická regrese na délce praxe (po deseti letech) s chybami
# opravenými na kazuistiky z téhož souboru (dvojice), Holmova oprava na počet řešení; podruhé i s věkem žáka a typem chování.
# složka skriptu: z příkazové řádky (Rscript) i z tlačítka Source v RStudiu
ZDE <- c(dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE))), "analyzy/scripts", ".")
ZDE <- ZDE[file.exists(file.path(ZDE, "k1_kody.R"))][1]
source(file.path(ZDE, "k1_kody.R"), encoding = "UTF-8")
a <- nacti_k1(); d <- a[!is.na(a$praxe_roky), ]; d$pasmo <- cut(d$praxe_roky, c(-1, 5, 20, 60), c("do5", "6az20", "nad20"))
d$kl <- ifelse(is.na(d$dvojice), paste0("s", seq_len(nrow(d))), paste0("d", d$dvojice))
CHV <- names(which(table(unlist(d$CH)) >= 50)); X <- sapply(CHV, function(k) as.integer(ano(d$CH, k)))
test <- function(y, kov) { M <- if (is.null(kov)) data.frame(y, p = d$praxe_roky / 10) else data.frame(y, p = d$praxe_roky / 10, kov)
  ok <- complete.cases(M); g <- glm(y ~ ., binomial, M[ok, ]); u <- rowsum(residuals(g, "working") * g$weights * model.matrix(g), d$kl[ok])
  V <- vcov(g) %*% crossprod(u) %*% vcov(g) * nrow(u) / (nrow(u) - 1); z <- coef(g)[["p"]]; c(or = exp(z), p = 2 * pnorm(-abs(z / sqrt(V["p", "p"])))) }
T <- do.call(rbind, lapply(RESENI, function(r) { y <- as.integer(ano(d$R, r)); p <- tapply(y, d$pasmo, mean); t1 <- test(y, NULL); t2 <- test(y, data.frame(vek = d$vek_zaka, X))
  data.frame(reseni = r, t(p), or_10let = t1[["or"]], p = t1[["p"]], or_10let_s_vekem_a_chovanim = t2[["or"]], p2 = t2[["p"]]) }))
T$p_holm <- p.adjust(T$p, "holm"); T$p2_holm <- p.adjust(T$p2, "holm"); T <- T[order(-T$nad20), ]
Q <- T; num <- sapply(Q, is.numeric); Q[num] <- lapply(Q[num], round, 5); names(Q)[2:4] <- levels(d$pasmo)
write.csv(Q, TAB("kap5_praxe.csv"), row.names = FALSE, fileEncoding = "UTF-8"); print(Q, row.names = FALSE)
m <- list(n = nrow(d), n_do5 = sum(d$pasmo == "do5"), n_6az20 = sum(d$pasmo == "6az20"), n_nad20 = sum(d$pasmo == "nad20"),
          median = median(d$praxe_roky), podil_pod_3 = round(mean(d$praxe_roky < 3), 4), n_reseni_holm = sum(T$p_holm < .05), n_reseni_holm_s_vekem = sum(T$p2_holm < .05))
v <- a[!is.na(a$vek_zaka), ]; v$pv <- cut(v$vek_zaka, c(-1, 10, 15, 30), c("do10", "11az15", "od16"))
for (r in c("rozhovor", "práce s kolektivem", "spolupráce s odborníky")) { p <- tapply(ano(v$R, r), v$pv, mean)
  for (q in names(p)) m[[paste0("vek_", gsub("[^a-z]", "", iconv(r, "UTF-8", "ASCII//TRANSLIT")), "_", q)]] <- round(p[[q]], 4) }
for (q in levels(v$pv)) m[[paste0("vek_n_", q)]] <- sum(v$pv == q)
for (i in seq_len(nrow(Q))) for (k in c("do5", "6az20", "nad20", "or_10let", "p2_holm")) m[[paste0(k, ":", Q$reseni[i])]] <- Q[i, k]
zapis(m, "kap5_praxe_cisla.csv", "43_praxe.R")
