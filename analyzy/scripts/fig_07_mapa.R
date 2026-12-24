# Obrázek 7.3: kde na osách leží řešení, v nichž anotátorky poznaly některý rámec (Studie 3).
# Hodnoty VÝHRADNĚ z vystupy/tabulky/kap7_polohy_ramcu_cisla.csv (skript 37_polohy_ramcu.R).
# Mapa ukazuje střední část škál od -2 do +2. Osa systémová–situační je jen v tabulce 7.2.

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)
man <- read.csv(file.path(SCR, "..", "..", "vystupy", "tabulky", "kap7_polohy_ramcu_cisla.csv"), encoding = "UTF-8")
val <- function(k) { v <- man$value[man$metric == k]; stopifnot(length(v) == 1); v }

R <- c(PBIS = "PBIS", SEL = "SEL", NVC = "NVC", restorativni = "restorativní\npraxe", bez_ramce = "řešení bez rámce")
b <- do.call(rbind, lapply(names(R), function(r) data.frame(r = r, t = R[[r]], bez = r == "bez_ramce",
  x = val(paste0("poloha_", r, "_humanisticke")), xl = val(paste0("poloha_lo_", r, "_humanisticke")), xh = val(paste0("poloha_hi_", r, "_humanisticke")),
  y = val(paste0("poloha_", r, "_reaktivni")), yl = val(paste0("poloha_lo_", r, "_reaktivni")), yh = val(paste0("poloha_hi_", r, "_reaktivni")))))
rownames(b) <- b$r
s <- seq(0, 2 * pi, length.out = 160)
plocha <- do.call(rbind, lapply(names(R), function(r) with(b[r, ], data.frame(r = r, x = x + (xh - xl) / 2 * cos(s), y = y + (yh - yl) / 2 * sin(s)))))
# umístění jmen: vedle bodu tak, aby nepřekrývala osy
jm <- data.frame(r = names(R), dx = c(0.17, 0, -0.08, -0.08, 0.08), dy = c(0.03, 0.1, 0, 0, 0.05), h = c(0, 0.5, 1, 1, 0), v = c(0.5, 0, 0.5, 0.5, 0))
b <- merge(b, jm, by = "r")

X <- c(-1.75, 1.25); Y <- c(-0.75, 1.75); mr <- function(z) gsub("-", "−", gsub(".", ",", format(z, trim = TRUE), fixed = TRUE), fixed = TRUE)
tx <- c(-1.5, -1, -0.5, 0.5, 1); ty <- c(-0.5, 0.5, 1, 1.5)
sip <- arrow(ends = "both", length = unit(0.09, "inches"), type = "closed")
p <- ggplot() +
  annotate("rect", xmin = X[1], xmax = X[2], ymin = Y[1], ymax = Y[2], fill = "#F6F7FC") +
  geom_segment(data = data.frame(a = tx), aes(x = a, xend = a), y = Y[1], yend = Y[2], color = "white", linewidth = 0.8) +
  geom_segment(data = data.frame(a = ty), aes(y = a, yend = a), x = X[1], xend = X[2], color = "white", linewidth = 0.8) +
  geom_polygon(data = plocha, aes(x, y, group = r, fill = r == "bez_ramce"), alpha = 0.10) + scale_fill_manual(values = c(MUNI_BLUE, "#444444"), guide = "none") +
  annotate("segment", x = X[1], xend = X[2], y = 0, yend = 0, linewidth = 0.55, arrow = sip) +
  annotate("segment", x = 0, xend = 0, y = Y[1], yend = Y[2], linewidth = 0.55, arrow = sip) +
  annotate("text", x = tx, y = -0.05, label = mr(tx), vjust = 1, size = 3.5, color = GREY_TEXT) +
  annotate("text", x = 0.05, y = ty, label = mr(ty), hjust = 0, size = 3.5, color = GREY_TEXT) +
  geom_point(data = b, aes(x, y, color = bez, shape = bez), size = 4.4, stroke = 1.2, fill = "white") +
  geom_text(data = b, aes(x + dx, y + dy, label = t, hjust = h, vjust = v, color = bez), fontface = ifelse(b$bez, "plain", "bold"), size = 4.7, lineheight = 0.9) +
  annotate("text", x = c(X[1] - 0.05, X[2] + 0.05, 0, 0), y = c(0, 0, Y[2] + 0.06, Y[1] - 0.06), label = c("humanistická", "behaviorální", "proaktivní", "reaktivní"),
           hjust = c(1, 0, 0.5, 0.5), vjust = c(0.5, 0.5, 0, 1), size = 4.7) +
  scale_color_manual(values = c(MUNI_BLUE, GREY_TEXT), guide = "none") + scale_shape_manual(values = c(16, 21), guide = "none") +
  coord_equal(xlim = c(X[1] - 0.62, X[2] + 0.62), ylim = c(Y[1] - 0.12, Y[2] + 0.12), clip = "off") +
  theme_void(base_size = 12) + theme(plot.background = element_rect(fill = "white", color = NA))
save_book_fig(file.path(FIG, "kap7_mapa_ramcu.png"), p, width = 7, height = 4.5)
cat("OK: kap7_mapa_ramcu\n")
