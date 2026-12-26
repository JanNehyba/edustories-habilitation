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

# ── Obrázek 6.1: shoda modelu s člověkem po kategoriích (n = počet dle člověka) ──
pk <- read.csv(file.path(TAB, "kap6_shoda_kategorie.csv"), encoding = "UTF-8")
pk <- pk[order(pk$shoda), ]
pk$kategorie <- nazev_reseni(pk$kategorie)
pk$kategorie <- factor(pk$kategorie, levels = pk$kategorie)
p1 <- ggplot(pk, aes(shoda, kategorie)) +
  geom_col(fill = MUNI_BLUE, width = 0.7) +
  geom_text(aes(label = podil_n(shoda, n_clovek)), parse = TRUE,
            hjust = -0.06, size = BOD(8.5), family = "Helvetica") +
  scale_x_continuous(labels = function(x) paste0(100 * x, " %"), limits = c(0, 1.32),
                     breaks = seq(0, 1, 0.25), expand = expansion(mult = c(0, 0))) +
  labs(x = "Shoda modelu s lidským kódem", y = NULL) + theme_book_h()
save_book_fig(file.path(FIG, "kap6_shoda_kategorie.png"), p1, height = 3.4)

# ── Obrázek C.1: matice záměn (řádky = člověk, sloupce = model; řádkové podíly) ──
kf <- read.csv(file.path(TAB, "kap6_konfuzni_matice.csv"), encoding = "UTF-8")
ord <- pk$kategorie[order(-pk$n_clovek)]              # podle četnosti u člověka
kf$clovek <- factor(nazev_reseni(kf$clovek), levels = rev(ord))
kf$model <- factor(nazev_reseni(kf$model), levels = ord)
stopifnot(!anyNA(kf$clovek), !anyNA(kf$model))
p2 <- ggplot(kf, aes(model, clovek, fill = podil)) +
  geom_tile(color = "white", linewidth = 0.4) +
  geom_text(aes(label = ifelse(podil == 0, "", ifelse(podil < 0.005, "< 1", sprintf("%.0f", 100 * podil + 1e-6)))),   # v procentech
            size = BOD(8), family = "Helvetica",
            color = ifelse(kf$podil > 0.70, "white", "black")) +
  modra_stupnice(c(0, 1)) +
  labs(x = "Kód modelu", y = "Lidský kód") + theme_book() +
  theme(axis.text.x = element_text(angle = 40, hjust = 1, size = 8.5),
        panel.grid = element_blank(), panel.grid.major.y = element_blank())
save_book_fig(file.path(FIG, "kap6_konfuzni.png"), p2, height = 4.3)

cat("OK: kap6_shoda_kategorie, kap6_konfuzni →", FIG, "\n")
