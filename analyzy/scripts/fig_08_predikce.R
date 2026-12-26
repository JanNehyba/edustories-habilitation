# Figura oddílu 8.6: predikce dopadu jazykovým modelem.
# Hodnoty VÝHRADNĚ z manifestu kap8_predikce_cisla.csv (zapisuje ho skript
# 29_predikce_offline.py z odpovědí modelů v data/processed/k3_predikce_raw.csv,
# které pořídil běh 26_k3_predikce_llm.py). Výstup (vystupy/obrazky/): kap8_predikce {png,pdf}.
# Barvy: model = PdF oranžová (GRAFICKY-MANUAL: AI = oranžová), tipování = šedá.
#
# Obrázek ukazuje, jaký podíl skutečných výsledků (konsenzus obou anotátorek) určil správně
# hlavní model a jaký by určilo tipování nejčastějšího výsledku (dlouhodobý úspěch: 0, 0, 100 %).

# Hlavní model; plyne z výběru na validační množině (příloha C.5).
PRIMARNI_MODEL <- "kimi_k3"

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)
TAB <- normalizePath(file.path(SCR, "..", "..", "vystupy", "tabulky"), mustWork = FALSE)
man <- read.csv(file.path(TAB, "kap8_predikce_cisla.csv"), encoding = "UTF-8")
val <- function(k) {
  v <- man$value[man$metric == k]
  if (length(v) != 1) stop("V manifestu chybí klíč: ", k)
  v
}
cz <- function(x, ...) format(x, decimal.mark = ",", ...)

KAT <- c(neu = "Neúspěch", ku = "Krátkodobý nebo\nčástečný úspěch", du = "Dlouhodobý úspěch")
model <- sapply(names(KAT), function(k)
  val(paste0("predikce_", PRIMARNI_MODEL, "_zero_shot_konsenzus_recall_", k)))
# Kontrola: tipování určuje vždy dlouhodobý úspěch, průměr jeho tří podílů je jedna třetina.
stopifnot(abs(val("predikce_majorita_konsenzus_bal_acc") - 1/3) < 1e-3)
d <- rbind(data.frame(kat = KAT, kdo = "model", hodnota = 100 * model),
           data.frame(kat = KAT, kdo = "tipování", hodnota = c(0, 0, 100)))
d$kat <- factor(d$kat, levels = rev(KAT))
d$kdo <- factor(d$kdo, levels = c("tipování", "model"))
# 62,5 % se nezaokrouhluje, aby popisek souhlasil s textem oddílu 8.6
d$popisek <- paste0(cz(ifelse(abs(d$hodnota %% 1 - 0.5) < 1e-6, d$hodnota, round(d$hodnota)),
                       trim = TRUE, drop0trailing = TRUE), " %")
LEG <- c(model = "Jazykový model", `tipování` = "Tipování nejčastějšího výsledku")
pA <- ggplot(d, aes(hodnota, kat, fill = kdo)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.65) +
  geom_text(aes(label = popisek), position = position_dodge(width = 0.75), hjust = -0.15,
            size = BOD(8.5), color = "black") +
  scale_fill_manual(values = c(model = PED_ORANGE, `tipování` = GREY_TEXT), labels = LEG,
                    breaks = c("model", "tipování"), name = NULL) +
  scale_x_continuous(limits = c(0, 114), breaks = seq(0, 100, 25),
                     labels = function(x) paste0(cz(x), " %"), expand = expansion(mult = c(0, 0))) +
  labs(x = "Podíl správně určených výsledků", y = NULL) +
  theme_book_h() +
  theme(legend.position = "top", legend.key.spacing.x = unit(18, "pt"))
save_book_fig(file.path(FIG, "kap8_predikce.png"), pA, height = 2.7)
cat("OK: kap8_predikce →", FIG, "\n")
