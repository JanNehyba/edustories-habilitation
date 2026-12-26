# Hloubková figura kapitoly 7 (Studie 3): forest reliability α (K2, 4 dimenze).
# Hodnoty VÝHRADNĚ z manifestu kap7_k2_shoda_cisla.csv (notebook 30).
# Graf poměrů šancí z ordinálního modelu kniha od 18. 12. 2026 neuvádí
# (hodnoty jsou v příloze C.3).

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)
dir.create(FIG, showWarnings = FALSE, recursive = TRUE)
man <- read.csv(file.path(SCR, "..", "..", "vystupy", "tabulky", "kap7_k2_shoda_cisla.csv"),
                encoding = "UTF-8")
val <- function(k) man$value[man$metric == k]

DIMY <- c(vhodnost = "Vhodnost",
          reaktivni = "Reaktivní–proaktivní",
          humanisticke = "Humanistická–behaviorální",
          systemove = "Systémová–situační")

# ── Obrázek 7.1: reliabilita hodnocení — ordinální α podle dimenzí (95% CI) ──
al <- do.call(rbind, lapply(names(DIMY), function(d) {
  data.frame(dim = DIMY[[d]],
             a = val(paste0("alpha_ord_final_", d)),
             lo = val(paste0("alpha_ci_lo_", d)),
             hi = val(paste0("alpha_ci_hi_", d)))
}))
al$dim <- factor(al$dim, levels = rev(unname(DIMY)))
p1 <- ggplot(al, aes(a, dim)) +
  geom_vline(xintercept = c(0.667, 0.8), linetype = c("dashed", "dotted"),
             color = GREY_TEXT, linewidth = 0.35) +
  geom_segment(aes(x = lo, xend = hi, yend = dim), color = MUNI_BLUE, alpha = 0.26, linewidth = 4.4, lineend = "butt") +
  geom_point(color = MUNI_BLUE, size = 2.1) +
  scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.2),
                     labels = cz_cislo) +
  labs(x = "Krippendorffovo ordinální α", y = NULL) + theme_book_h()
save_book_fig(file.path(FIG, "kap7_alpha.png"), p1, height = 2)

cat("OK: kap7_alpha →", FIG, "\n")
