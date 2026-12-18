# Hloubková figura kapitoly 7 (Studie 3): forest reliability α (K2, 4 dimenze).
# Hodnoty VÝHRADNĚ z manifestu kap7_k2_shoda_cisla.csv (notebook 30).
# Graf poměrů šancí z ordinálního modelu kniha od 18. 12. 2026 neuvádí
# (hodnoty jsou v tabulce C.2).

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)
dir.create(FIG, showWarnings = FALSE, recursive = TRUE)
man <- read.csv(file.path(SCR, "..", "..", "vystupy", "tabulky", "kap7_k2_shoda_cisla.csv"),
                encoding = "UTF-8")
val <- function(k) man$value[man$metric == k]

DIMY <- c(vhodnost = "vhodnost",
          reaktivni = "reaktivní–proaktivní",
          humanisticke = "humanistická–behaviorální",
          systemove = "systémová–situační")

# ── Obrázek: reliabilita hodnocení — ordinální α podle dimenzí (95% CI) ──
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
  geom_errorbarh(aes(xmin = lo, xmax = hi), height = 0.15,
                 color = MUNI_BLUE, linewidth = 0.7) +
  geom_point(color = MUNI_BLUE, size = 3) +
  scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.2),
                     labels = function(x) format(x, decimal.mark = ",")) +
  labs(x = "Krippendorffovo ordinální α (95% IS)", y = NULL) + theme_book_h()
save_book_fig(file.path(FIG, "kap7_alpha.png"), p1, width = 7.5, height = 2.8)

cat("OK: kap7_alpha →", FIG, "\n")
