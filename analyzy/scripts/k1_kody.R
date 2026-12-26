# Společné načtení kódů první etapy pro skripty 41 až 44: řešení a chování jako matice ano/ne, bez textů.
# Štítky se čistí stejně jako v 35_doplnky_cisla.py a v notebooku 10_korpus.qmd (malá písmena, překlep, vyřazené kategorie).
BASE <- if (exists("ZDE")) ZDE else dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)[1]))
ROOT <- normalizePath(file.path(BASE, "../.."))
PROC <- function(f) file.path(ROOT, "data/processed", f)
TAB  <- function(f) file.path(ROOT, "vystupy/tabulky", f)
VYRAZENO <- c("-", "?", "(zvolit)", "proaktivní řešení", "humor", "diagnóza", "")
RESENI <- c("rozhovor", "spolupráce s odborníky", "podpora", "důsledky", "upozornění", "přemístění žáka",
            "práce s kolektivem", "nerespektující komunikace", "dohoda", "(kázeňské) tresty", "fyzické zakročení")
VZTAH  <- c("práce s kolektivem", "dohoda", "podpora", "rozhovor")
DONUC  <- c("(kázeňské) tresty", "přemístění žáka", "fyzické zakročení", "nerespektující komunikace")
kody <- function(x) lapply(strsplit(tolower(ifelse(is.na(x), "", x)), "[;,]"), function(v) {
  v <- trimws(v); v[v == "spolupráce s odbonríky"] <- "spolupráce s odborníky"; setdiff(unique(v), VYRAZENO) })
ano <- function(L, k) vapply(L, function(v) any(v %in% k), logical(1))
nacti_k1 <- function() {
  k <- read.csv(PROC("k1_rez_ids.csv"), encoding = "UTF-8", colClasses = "character")
  v <- read.csv(PROC("k1_vypravec.csv"), encoding = "UTF-8", colClasses = c(mat_id = "character"))
  d <- merge(k[, c("mat_id", "case_uid", "problems_annotated", "solutions_annotated", "implications_annotated")], v, by = "mat_id"); stopifnot(nrow(d) == nrow(k))
  d$R <- kody(d$solutions_annotated); d$CH <- kody(d$problems_annotated)
  d[lengths(d$R) > 0, ]
}
zapis <- function(m, soubor, skript) {
  d <- data.frame(metric = names(m), value = vapply(m, function(x) as.character(x), ""), skript = paste0("analyzy/scripts/", skript))
  write.csv(d, TAB(soubor), row.names = FALSE, fileEncoding = "UTF-8", quote = FALSE); cat(paste(d$metric, "=", d$value), sep = "\n")
}
