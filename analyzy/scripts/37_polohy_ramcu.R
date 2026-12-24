# Poloha řešení s rozpoznaným rámcem na třech osách (Studie 3, obrázek 7.3 a tabulka 7.2).
#
# Jednotkou je hodnocení jednoho řešení jednou anotátorkou. Pro každý rámec bereme hodnocení,
# v nichž ho anotátorka označila (jedno hodnocení může mít rámců víc), a pro srovnání hodnocení
# bez rámce. Polohu na ose odhaduje lineární smíšený model bez vysvětlujících proměnných,
# kazuistika a anotátorka jsou náhodné. Prostý průměr nestačí: rámce značily anotátorky velmi
# nestejně často a průměr by ukazoval hlavně úsudek té, která rámec značila nejvíc.
# Druhý model (osa reaktivní–proaktivní) má všechny rámce a zdroj řešení najednou a ukazuje, kolik
# z rozdílu proti hodnocením bez rámce zůstane, když se zohlední, že rámce anotátorky rozpoznávaly
# častěji u generovaných řešení. Intervaly jsou 95% se Satterthwaitovými stupni volnosti, protože anotátorek je jen šest.
#
# Vstup:  data/processed/kap7_hodnoceni_pseudo.csv (jen čtení; bez textů kazuistik)
# Výstup: vystupy/tabulky/kap7_polohy_ramcu_cisla.csv
# Kontrola: počet označení rámců musí souhlasit s klíčem ramce_n_labelu_celkem v kap7_k2_shoda_cisla.csv.

suppressPackageStartupMessages({library(lme4); library(lmerTest); library(digest)})
SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
H2 <- normalizePath(file.path(SCR, "..", ".."))
SRC <- file.path(H2, "data", "processed", "kap7_hodnoceni_pseudo.csv")
TAB <- file.path(H2, "vystupy", "tabulky")

d <- read.csv(SRC, encoding = "UTF-8")
OSY <- c(reaktivni = "Jak.moc.je.popisovane.reseni.reaktivni.nebo.proaktivni.",
         humanisticke = "Jak.moc.je.popisovane.reseni.humanisticky.nebo.behavioralne.orientovane.",
         systemove = "Jak.moc.je.popisovane.reseni.systemove.nebo.situacni.")
RAMCE <- c(PBIS = "PBIS", SEL = "SEL", NVC = "NVC", restorativni = "Restorativní")

pole <- cbind(d$Pristup.I, d$Pristup.II, d$Pristup.III); pole[is.na(pole)] <- ""
stopifnot(all(pole %in% c("", "nic", RAMCE)))
klic <- paste(d$Id, d$anotator_name, d$Reseni_gen_AI)
ma <- sapply(RAMCE, function(r) ave(as.integer(rowSums(pole == r) > 0), klic, FUN = max))
ma <- cbind(ma, bez_ramce = as.integer(rowSums(ma) == 0))

ref <- read.csv(file.path(TAB, "kap7_k2_shoda_cisla.csv"), encoding = "UTF-8")
n_label <- sum(ma[!duplicated(klic), names(RAMCE)])
stopifnot(n_label == as.numeric(ref$value[ref$metric == "ramce_n_labelu_celkem"]))

man <- list()
put <- function(k, v) man[[length(man) + 1]] <<- data.frame(metric = k, value = round(as.numeric(v), 4))
put("poloha_n_oznaceni", n_label)
put("poloha_nvc_max_jedna_anotatorka", max(tapply(ma[!duplicated(klic), "NVC"], d$anotator_name[!duplicated(klic)], sum)))
for (r in colnames(ma)) {
  put(paste0("poloha_n_", r), sum(ma[!duplicated(klic) & !is.na(ave(d$Hodnoceni, klic, FUN = function(x) mean(x, na.rm = TRUE))), r]))
  for (o in names(OSY)) {
    x <- d[ma[, r] == 1 & d$Otazka == OSY[[o]] & !is.na(d$Hodnoceni), ]
    m <- lmer(Hodnoceni ~ 1 + (1 | Id) + (1 | anotator_name), data = x)
    k <- summary(m)$coefficients[1, ]; t <- qt(0.975, k[["df"]])
    put(paste("poloha", r, o, sep = "_"), k[["Estimate"]])
    put(paste("poloha_lo", r, o, sep = "_"), k[["Estimate"]] - t * k[["Std. Error"]])
    put(paste("poloha_hi", r, o, sep = "_"), k[["Estimate"]] + t * k[["Std. Error"]])
    cat(sprintf("%-13s %-13s n=%4d  %5.2f [%5.2f; %5.2f] df=%.1f%s\n", r, o, nrow(x), k[["Estimate"]], k[["Estimate"]] - t * k[["Std. Error"]],
                k[["Estimate"]] + t * k[["Std. Error"]], k[["df"]], if (isSingular(m)) " SINGULÁRNÍ" else ""))
  }
}
rr <- names(RAMCE); x <- cbind(d, ma)[d$Otazka == OSY[["reaktivni"]] & !is.na(d$Hodnoceni), ]
m <- lmer(as.formula(paste("Hodnoceni ~", paste(rr, collapse = " + "), "+ Reseni_gen_AI + (1 | Id) + (1 | anotator_name)")), data = x)
k <- summary(m)$coefficients
for (r in rr) { t <- qt(0.975, k[r, "df"]); e <- k[r, "Estimate"]; s <- k[r, "Std. Error"]
  put(paste0("rozdil_reaktivni_", r), e); put(paste0("rozdil_reaktivni_lo_", r), e - t * s); put(paste0("rozdil_reaktivni_hi_", r), e + t * s)
  cat(sprintf("po zohlednění zdroje %-13s %5.2f [%5.2f; %5.2f]\n", r, e, e - t * s, e + t * s)) }
for (r in colnames(ma)) put(paste0("podil_AI_", r), mean(x$Reseni_gen_AI[x[[r]] == 1] == 0))
out <- do.call(rbind, man)
out$skript <- "analyzy/scripts/37_polohy_ramcu.R"; out$data_sha <- digest(file = SRC, algo = "sha256"); out$seed <- ""; out$datum <- format(Sys.Date())
con <- file(file.path(TAB, "kap7_polohy_ramcu_cisla.csv"), "wb"); write.csv(out, con, row.names = FALSE, quote = FALSE, eol = "\n"); close(con)
