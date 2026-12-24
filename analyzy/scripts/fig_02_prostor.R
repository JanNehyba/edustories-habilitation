# Obrázek 2.1: prostor řešení. Tři osy ze Studie 3 a přibližná poloha čtyř rámců.
# Polohy NEJSOU měření: vycházejí z definic rámců v kódovacím manuálu druhé etapy
# (příloha A.2) a popisek obrázku to říká. Osy: x humanistická–behaviorální,
# y reaktivní–proaktivní, z situační–systémová (do hloubky).

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)

# šikmá projekce: hloubka jde doprava nahoru
P <- function(x, y, z) data.frame(X = x + 0.42 * z, Y = y + 0.46 * z)
usek <- function(a, b, typ) cbind(P(a[1], a[2], a[3]), setNames(P(b[1], b[2], b[3]), c("Xe", "Ye")), typ = typ)

r <- data.frame(
  ramec = c("PBIS", "SEL", "Restorativní\npraxe", "NVC"),
  x = c(0.10, -0.45, -0.62, -0.88), y = c(0.80, 0.70, -0.25, 0.60), z = c(0.75, 0.40, 0.15, -0.65))
b <- cbind(r, P(r$x, r$y, r$z)); pod <- P(r$x, -1, r$z); b$Xp <- pod$X; b$Yp <- pod$Y

roh <- function(y) rbind(P(-1, y, -1), P(1, y, -1), P(1, y, 1), P(-1, y, 1))
hrany <- rbind(
  usek(c(-1, 1, -1), c(1, 1, -1), "h"), usek(c(1, 1, -1), c(1, 1, 1), "h"), usek(c(1, 1, 1), c(-1, 1, 1), "h"), usek(c(-1, 1, 1), c(-1, 1, -1), "h"),
  usek(c(-1, -1, -1), c(-1, 1, -1), "h"), usek(c(1, -1, -1), c(1, 1, -1), "h"), usek(c(1, -1, 1), c(1, 1, 1), "h"), usek(c(-1, -1, 1), c(-1, 1, 1), "h"))
osy <- rbind(usek(c(-1.18, 0, 0), c(1.18, 0, 0), "x"), usek(c(0, -1.18, 0), c(0, 1.18, 0), "y"), usek(c(0, 0, -1.3), c(0, 0, 1.3), "z"))
pop <- rbind(
  cbind(P(-1.24, 0, 0), t = "Humanistická", h = 1, v = 0.5), cbind(P(1.24, 0, 0), t = "Behaviorální", h = 0, v = 0.5),
  cbind(P(0, 1.28, 0), t = "Proaktivní", h = 0.5, v = 0), cbind(P(0, -1.28, 0), t = "Reaktivní", h = 0.5, v = 1),
  cbind(P(0, 0, 1.36), t = "Systémová", h = 0.3, v = -0.05), cbind(P(0, 0, -1.36), t = "Situační", h = 1.08, v = 0.75))

# dvouřádkový popisek ve dvou kusech, aby bílý podklad přerušil svislici NVC co nejméně
rp <- b[grepl("^Rest", b$ramec), ]; pr <- data.frame(X = rp$X - 0.09, Y = rp$Y - 0.075, t = c("Restorativní", "praxe"), v = c(-0.02, 1.02))

p <- ggplot() +
  geom_polygon(data = roh(-1), aes(X, Y), fill = "#F3F4FB", color = GREY_LINE, linewidth = 0.35) +
  geom_segment(data = rbind(usek(c(-1, -1, 0), c(1, -1, 0), "k"), usek(c(0, -1, -1), c(0, -1, 1), "k")), aes(X, Y, xend = Xe, yend = Ye),
               color = GREY_LINE, linewidth = 0.4) +
  geom_segment(data = hrany, aes(X, Y, xend = Xe, yend = Ye), color = GREY_LINE, linewidth = 0.3, linetype = "22") +
  geom_segment(data = osy, aes(X, Y, xend = Xe, yend = Ye), color = "black", linewidth = 0.6,
               arrow = arrow(ends = "both", length = unit(0.09, "inches"), type = "closed")) +
  geom_segment(data = b, aes(X, Y, xend = Xp, yend = Yp), color = MUNI_BLUE, linewidth = 0.45, linetype = "12") +
  geom_point(data = b, aes(Xp, Yp), shape = 4, size = 2.2, color = MUNI_BLUE, stroke = 0.7) +
  geom_label(data = pr, aes(X, Y, label = t), hjust = 1, vjust = pr$v, size = 5, fontface = "bold", color = MUNI_BLUE, fill = "white", linewidth = 0, label.padding = unit(0.04, "lines")) +
  geom_label(data = subset(b, !grepl("^Rest", ramec)), aes(X, Y, label = ramec), hjust = c(0, 1, 1), nudge_x = c(0.07, -0.07, -0.07),
             size = 5, fontface = "bold", color = MUNI_BLUE, lineheight = 0.9, fill = "white", linewidth = 0, label.padding = unit(0.08, "lines")) +
  geom_point(data = b, aes(X, Y), size = 4.6, color = MUNI_BLUE) +
  geom_label(data = pop, aes(X, Y, label = t, hjust = h, vjust = v), size = 5, fill = "white", linewidth = 0, label.padding = unit(0.08, "lines")) +
  coord_equal(clip = "off") + scale_x_continuous(expand = expansion(add = c(0.95, 0.95))) + scale_y_continuous(expand = expansion(add = 0.16)) +
  theme_void(base_size = 12) + theme(plot.background = element_rect(fill = "white", color = NA))
save_book_fig(file.path(FIG, "kap2_prostor.png"), p, width = 7, height = 4.9, tisk = FALSE)
cat("OK: kap2_prostor →", FIG, "\n")
