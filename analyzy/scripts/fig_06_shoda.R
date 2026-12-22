# Figury kapitoly 6 (Studie 2): shoda člověk × model po kategoriích,
# konfuzní matice.
# Vstupy VÝHRADNĚ z vystupy/tabulky/ (CSV + manifest z notebooku 20).

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)
TAB <- normalizePath(file.path(SCR, "..", "..", "vystupy", "tabulky"), mustWork = FALSE)
dir.create(FIG, showWarnings = FALSE, recursive = TRUE)
man <- read.csv(file.path(TAB, "kap6_kodovani_cisla.csv"), encoding = "UTF-8")
val <- function(k) man$value[man$metric == k]

# ── Obrázek: shoda modelu s člověkem po kategoriích (n = počet dle člověka) ──
pk <- read.csv(file.path(TAB, "kap6_shoda_kategorie.csv"), encoding = "UTF-8")
pk <- pk[order(pk$shoda), ]
pk$kategorie <- factor(pk$kategorie, levels = pk$kategorie)
p1 <- ggplot(pk, aes(shoda, kategorie)) +
  geom_col(fill = MUNI_BLUE, width = 0.7) +
  geom_text(aes(label = paste0(sprintf("%.0f", 100 * shoda), " % (n=", n_clovek, ")")),
            hjust = -0.06, size = 2.9, family = "Helvetica") +
  scale_x_continuous(labels = function(x) paste0(100 * x, " %"), limits = c(0, 1.25),
                     breaks = seq(0, 1, 0.25), expand = expansion(mult = c(0, 0))) +
  labs(x = "shoda modelu s lidským kódem", y = NULL) + theme_book_h()
save_book_fig(file.path(FIG, "kap6_shoda_kategorie.png"), p1, width = 7.5, height = 3.9)

# ── Obrázek: konfuzní matice (řádky = člověk, sloupce = model; řádkově norm.) ──
kf <- read.csv(file.path(TAB, "kap6_konfuzni_matice.csv"), encoding = "UTF-8")
ord <- pk$kategorie[order(-pk$n_clovek)]              # podle četnosti u člověka
kf$clovek <- factor(kf$clovek, levels = rev(ord))
kf$model <- factor(kf$model, levels = ord)
p2 <- ggplot(kf, aes(model, clovek, fill = podil)) +
  geom_tile(color = "white", linewidth = 0.4) +
  geom_text(aes(label = ifelse(podil < 0.005, "",
                               sub(".", ",", sprintf("%.2f", podil), fixed = TRUE))),
            size = 2.4, family = "Helvetica",
            color = ifelse(kf$podil > 0.45, "white", "black")) +
  scale_fill_gradient(low = "#EEF0F8", high = MUNI_BLUE, limits = c(0, 1),
                      name = "podíl řádku",
                      labels = function(x) format(x, decimal.mark = ",")) +
  labs(x = "kód modelu", y = "kód člověka") + theme_book() +
  theme(axis.text.x = element_text(angle = 35, hjust = 1),
        panel.grid = element_blank(), legend.position = "right")
save_book_fig(file.path(FIG, "kap6_konfuzni.png"), p2, width = 8.5, height = 5.2)

cat("OK: kap6_shoda_kategorie, kap6_konfuzni →", FIG, "\n")
