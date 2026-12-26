# Obrázek 4.1: kdy vznikala data knihy. Data jsou z registru anotačních událostí
# (tabulka C.1) a z projektové dokumentace.

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)
D <- as.Date
pruh <- data.frame(
  r = c(4, 4, 3, 3, 2, 2, 1, 1),
  od = D(c("2021-01-01", "2023-09-01", "2023-12-01", "2024-05-27", "2025-04-01", "2025-06-01", "2026-01-01", "2026-03-01")),
  do = D(c("2023-09-01", "2026-10-31", "2024-05-27", "2024-08-22", "2025-06-01", "2025-06-30", "2026-03-01", "2026-09-08")),
  typ = c("sber", "projekt", "priprava", "final", "priprava", "final", "priprava", "final"))
rady <- data.frame(r = 4:1, t = c("Sběr kazuistik", "První etapa\n(Studie 1 a 2)", "Druhá etapa\n(Studie 3)", "Třetí etapa\n(Studie 4)"))
rez <- data.frame(x = D(c("2024-08-15", "2026-05-15")), t = c("Řez korpusu\nsrpen 2024", "Řez korpusu\nkvěten 2026"))
BAR <- c(sber = GREY_LINE, projekt = "#8A8A8A", priprava = "#99BBEE", final = MUNI_BLUE)
LEG <- c(sber = "Sběr před projektem Edustories", projekt = "Sběr v projektu Edustories", priprava = "Zácvik a zkušební kódování", final = "Finální kódování")
pruh$typ <- factor(pruh$typ, levels = names(BAR))
p <- ggplot() +
  geom_segment(data = rez, aes(x, 0.62, xend = x, yend = 4.72), color = "black", linewidth = 0.5, linetype = "42") +
  geom_rect(data = pruh, aes(xmin = od, xmax = do, ymin = r - 0.26, ymax = r + 0.26, fill = typ)) +
  geom_text(data = rez, aes(x, 5.0, label = t), size = 3.6, lineheight = 0.9, color = "black") +
  annotate("point", x = D("2026-07-22"), y = 1, shape = 23, size = 3, fill = "white", color = "white") +
  scale_fill_manual(values = BAR, labels = LEG, name = NULL, guide = guide_legend(nrow = 2)) +
  scale_y_continuous(breaks = rady$r, labels = rady$t, limits = c(0.38, 5.42), expand = c(0, 0)) +
  scale_x_date(breaks = D(paste0(2021:2027, "-01-01")), labels = 2021:2027, limits = D(c("2021-01-01", "2027-01-01")), expand = expansion(add = c(20, 60))) +
  labs(x = NULL, y = NULL) + theme_book_h() +
  theme(legend.position = "bottom", legend.text = element_text(size = 10.5), legend.key.spacing.x = unit(18, "pt"), axis.text.x = element_text(size = 10.5), axis.text.y = element_text(size = 11, hjust = 1))
save_book_fig(file.path(FIG, "kap4_casova_osa.png"), p, width = 7.2, height = 3.9, tisk = FALSE)
cat("OK: kap4_casova_osa →", FIG, "\n")
