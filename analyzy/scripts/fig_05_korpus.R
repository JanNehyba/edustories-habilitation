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

# ── Obrázek 5.3: typy řešení K1 (počet kazuistik s kategorií) ──
res <- read.csv(file.path(SCR, "..", "..", "vystupy", "tabulky", "kap5_k1_kategorie.csv"),
                encoding = "UTF-8")
res <- res[res$dimenze == "reseni", ]
res$value <- res$pripadu
res <- res[order(res$value), ]
res$kategorie <- nazev_reseni(res$kategorie)
res$kategorie <- factor(res$kategorie, levels = res$kategorie)
p2 <- ggplot(res, aes(value, kategorie)) +
  geom_col(fill = MUNI_BLUE, width = 0.68) +
  geom_text(aes(label = format(value, big.mark = " ")),
            hjust = -0.2, size = BOD(8.5), family = "Helvetica") +
  scale_x_continuous(expand = expansion(mult = c(0, 0.14))) +
  labs(x = "Počet kazuistik", y = NULL) +
  theme_book_h()
save_book_fig(file.path(FIG, "kap5_k1_reseni.png"), p2, height = 3.2)

cat("OK: kap5_k1_reseni →", FIG, "\n")
