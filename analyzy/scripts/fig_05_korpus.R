# Figury kapitoly 5 (Studie 1): frekvence typů řešení K1.
# Hodnoty VÝHRADNĚ z manifestu kap5_korpus_cisla.csv (brána: žádná ruční čísla).
# Výstup: vystupy/obrazky/kap5_k1_reseni.{png,pdf}
# Graf růstu korpusu kniha od 18. 12. 2026 neuvádí (hodnoty jsou v tabulce 5.1).

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)
dir.create(FIG, showWarnings = FALSE, recursive = TRUE)
man <- read.csv(file.path(SCR, "..", "..", "vystupy", "tabulky", "kap5_korpus_cisla.csv"),
                encoding = "UTF-8")
val <- function(k) man$value[man$metric == k]

# ── Obrázek 5.4: typy řešení K1 (počet kazuistik s kategorií, top 8) ──
res <- man[grepl("^k1_reseni_pripadu:", man$metric), ]
res$kategorie <- sub("^k1_reseni_pripadu:", "", res$metric)
res <- res[order(res$value), ]
res <- tail(res, 8)
res$kategorie <- factor(res$kategorie, levels = res$kategorie)
p2 <- ggplot(res, aes(value, kategorie)) +
  geom_col(fill = MUNI_BLUE, width = 0.68) +
  geom_text(aes(label = format(value, big.mark = " ")),
            hjust = -0.15, size = 3.2, family = "Helvetica") +
  scale_x_continuous(expand = expansion(mult = c(0, 0.14))) +
  labs(x = "počet kazuistik s kategorií", y = NULL) +
  theme_book_h()
save_book_fig(file.path(FIG, "kap5_k1_reseni.png"), p2, width = 7.5, height = 3.6)

cat("OK: kap5_k1_reseni →", FIG, "\n")
