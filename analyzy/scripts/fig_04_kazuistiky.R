# Obrázek 4.2: z kterých kazuistik vychází která studie. Počty z manifestů kap5_korpus_cisla, kap6_kodovani_cisla,
# kap7_k2_shoda_cisla a kap8_kvalita_cisla, nic se tu nepočítá. Spuštění: Rscript habilitace-2/analyzy/scripts/fig_04_kazuistiky.R
SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) dirname(sub("--file=", "", grep("--file=", commandArgs(FALSE), value = TRUE)[1])))
source(file.path(SCR, "theme_book.R"), encoding = "UTF-8")
ROOT <- normalizePath(file.path(SCR, "..", "..")); FIG <- file.path(ROOT, "vystupy", "obrazky")
cti <- function(f, k) { d <- read.csv(file.path(ROOT, "vystupy", "tabulky", f), encoding = "UTF-8"); n <- names(d)
  i <- if ("nazev" %in% n) "nazev" else "metric"; v <- if ("hodnota" %in% n) "hodnota" else "value"; x <- as.numeric(d[[v]][trimws(d[[i]]) == k]); stopifnot(length(x) == 1); x }
f <- function(x) format(x, big.mark = " ", trim = TRUE)
N <- list(rez24 = cti("kap5_korpus_cisla.csv", "rust_S4082024"), s1 = cti("kap5_korpus_cisla.csv", "n_k1_rez"), s2 = cti("kap6_kodovani_cisla.csv", "n_paru_llm_clovek"),
          s3 = cti("kap7_k2_shoda_cisla.csv", "n_kazuistik"), rez26 = cti("kap5_korpus_cisla.csv", "n_korpus_s6"), s4 = cti("kap8_kvalita_cisla.csv", "n_kazuistik_k3_unikat"),
          par = cti("kap8_kvalita_cisla.csv", "k1k3_n_par"))
B <- data.frame(id = c("rez24", "s1", "s2", "s3", "rez26", "s4"), x = c(3.6, 1.25, 3.6, 5.95, 8.9, 8.9), y = c(3, 1.35, 1.35, 1.35, 3, 1.35), typ = c("rez", "st", "st", "st", "rez", "st"),
  t = c(sprintf("Řez ze srpna 2024\n%s záznamů", f(N$rez24)), sprintf("Studie 1\n%s ručně\nkódovaných kazuistik", f(N$s1)), sprintf("Studie 2\n%s kazuistik s jediným\ntypem řešení", f(N$s2)),
        sprintf("Studie 3\n%s dvojic řešení\nučitele a modelu", f(N$s3)), sprintf("Řez z května 2026\n%s zveřejněných\nkazuistik", f(N$rez26)),
        sprintf("Studie 4\n%s posouzených\nkazuistik", f(N$s4))))
w <- 1.08; h <- 0.5
S <- data.frame(x = c(3.6, 3.6, 3.6, 8.9), xe = c(1.25, 3.6, 5.95, 8.9), y = 3 - h, ye = 1.35 + h)
p <- ggplot() +
  geom_segment(data = S, aes(x, y, xend = xe, yend = ye), color = "grey35", linewidth = 0.5, arrow = grid::arrow(length = grid::unit(6, "pt"), type = "closed")) +
  annotate("segment", x = c(1.25, 1.25, 8.9), xend = c(1.25, 8.9, 8.9), y = c(1.35 - h, 0.42, 0.42), yend = c(0.42, 0.42, 1.35 - h), linetype = "42", color = "grey35", linewidth = 0.5) +
  annotate("label", x = 5.08, y = 0.42, label = sprintf("%s kazuistik posouzených v obou studiích", f(N$par)), size = 3.6, fill = "white", linewidth = 0, label.padding = grid::unit(4, "pt")) +
  geom_rect(data = B, aes(xmin = x - w, xmax = x + w, ymin = y - h, ymax = y + h, fill = typ), color = MUNI_BLUE, linewidth = 0.5) +
  geom_text(data = B, aes(x, y, label = t, color = typ), size = 3.5, lineheight = 0.95) +
  scale_fill_manual(values = c(rez = MUNI_BLUE, st = "#E6E6FC"), guide = "none") + scale_color_manual(values = c(rez = "white", st = "black"), guide = "none") +
  coord_cartesian(xlim = c(0.1, 10.05), ylim = c(0.2, 3.6), expand = FALSE) + theme_void()
save_book_fig(file.path(FIG, "kap4_kazuistiky.png"), p, width = 7.2, height = 3.1, tisk = FALSE)
cat("OK: kap4_kazuistiky\n")
