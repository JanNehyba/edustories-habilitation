# Obrázek 7.3: kde na třech osách leží řešení, v nichž anotátorky poznaly některý rámec (Studie 3).
# Hodnoty VÝHRADNĚ z vystupy/tabulky/kap7_polohy_ramcu_cisla.csv (skript 37_polohy_ramcu.R).
# Bod = odhad ze smíšeného modelu, světlý pruh = 95% interval spolehlivosti.

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)
man <- read.csv(file.path(SCR, "..", "..", "vystupy", "tabulky", "kap7_polohy_ramcu_cisla.csv"), encoding = "UTF-8")
val <- function(k) { v <- man$value[man$metric == k]; stopifnot(length(v) == 1); v }

RAMCE <- c(SEL = "SEL", PBIS = "PBIS", NVC = "NVC", restorativni = "Restorativní\npraxe", bez_ramce = "Řešení\nbez rámce")
OSY <- c("reaktivni", "humanisticke", "systemove")
d <- expand.grid(r = names(RAMCE), o = OSY, stringsAsFactors = FALSE)
d$e <- mapply(function(r, o) val(paste("poloha", r, o, sep = "_")), d$r, d$o)
d$lo <- mapply(function(r, o) val(paste("poloha_lo", r, o, sep = "_")), d$r, d$o)
d$hi <- mapply(function(r, o) val(paste("poloha_hi", r, o, sep = "_")), d$r, d$o)
d$y <- length(RAMCE) + 1 - match(d$r, names(RAMCE)); d$bez <- d$r == "bez_ramce"; d$o <- factor(d$o, OSY)
poly <- data.frame(o = factor(rep(OSY, each = 2), OSY), x = rep(c(-2.12, 2.12), 3), h = rep(c(0, 1), 3),
                   t = c("Reaktivní", "Proaktivní", "Humanistická", "Behaviorální", "Systémová", "Situační"))

p <- ggplot(d, aes(e, y)) +
  annotate("rect", xmin = -2, xmax = 2, ymin = 0.45, ymax = 5.55, fill = "#F6F7FC") +
  annotate("segment", x = c(-2, -1, 1, 2), xend = c(-2, -1, 1, 2), y = 0.45, yend = 5.55, color = "white", linewidth = 0.5) +
  annotate("segment", x = 0, xend = 0, y = 0.45, yend = 5.55, color = GREY_TEXT, linewidth = 0.4) +
  geom_segment(aes(x = lo, xend = hi, yend = y, color = bez), linewidth = 4.4, alpha = 0.26, lineend = "butt") +
  geom_point(aes(color = bez, shape = bez), size = 2.1, stroke = 0.9, fill = "white") +
  geom_text(data = poly, aes(x, 5.72, label = t, hjust = h), vjust = 0, size = BOD(8), family = "Helvetica") +
  scale_color_manual(values = c(MUNI_BLUE, GREY_TEXT), guide = "none") + scale_shape_manual(values = c(16, 21), guide = "none") +
  scale_x_continuous(breaks = -2:2, labels = cz_cislo, expand = expansion(add = 0)) +
  scale_y_continuous(breaks = length(RAMCE):1, labels = RAMCE, limits = c(0.45, 6.15), expand = expansion(add = 0)) +
  coord_cartesian(xlim = c(-2, 2), clip = "off") + facet_wrap(~o, nrow = 1) + labs(x = "Průměrné hodnocení (−2 až +2)", y = NULL) +
  theme_book_h() + theme(panel.grid = element_blank(), panel.grid.major.x = element_blank(), strip.text = element_blank(),
                         panel.spacing = unit(0.26, "inches"), plot.margin = margin(2, 9, 2, 2), axis.text.y = element_text(lineheight = 0.9))
save_book_fig(file.path(FIG, "kap7_polohy_ramcu.png"), p, height = 2.5)
cat("OK: kap7_polohy_ramcu\n")
