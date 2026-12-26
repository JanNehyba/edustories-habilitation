# Obrázek 5.6: toky chování → řešení → dopad v první anotační etapě.
# Hodnoty VÝHRADNĚ z vystupy/tabulky/kap5_toky.csv (skript 36_toky_k1.py).
# Každá kazuistika jednou, podle první uvedené kategorie. Barva = popsaný dopad.
# Bez dalších balíčků: pásy jsou obyčejné polygony v ggplot2.

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)
TAB <- normalizePath(file.path(SCR, "..", "..", "vystupy", "tabulky"), mustWork = FALSE)
d <- read.csv(file.path(TAB, "kap5_toky.csv"), encoding = "UTF-8")

DOPAD <- c("Dlouhodobý úspěch", "Částečný úspěch", "Krátkodobý úspěch", "Neúspěch")
BARVY <- setNames(c(MUNI_BLUE, "#A3B6F7", "#CFD9FB", "#707070"), DOPAD)
stopifnot(all(d$dopad %in% DOPAD))
d$reseni <- nazev_reseni(d$reseni)
poradi <- function(x, posledni = character(0)) {
  s <- sort(tapply(d$n, d[[x]], sum), decreasing = TRUE)
  c(setdiff(names(s), posledni), intersect(posledni, names(s)))
}
UROVNE <- list(chovani = poradi("chovani"), reseni = poradi("reseni", "Jiná řešení"), dopad = DOPAD)

N <- sum(d$n); MEZERA <- 0.028 * N; SIRKA <- 0.045
uzly <- do.call(rbind, lapply(seq_along(UROVNE), function(i) {
  u <- UROVNE[[i]]; n <- as.numeric(tapply(d$n, factor(d[[names(UROVNE)[i]]], levels = u), sum))
  vyska <- N + MEZERA * (length(u) - 1); shora <- (N + MEZERA * 6 - vyska) / 2
  y1 <- -(shora + cumsum(c(0, head(n + MEZERA, -1))))
  data.frame(sloupec = i, kat = u, n = n, y1 = y1, y0 = y1 - n)
}))

# pás = jedna trojice; v každém uzlu se pásy řadí tak, aby se co nejméně křížily
f <- lapply(names(UROVNE), function(v) as.integer(factor(d[[v]], levels = UROVNE[[v]])))
umisti <- function(sl, klic) {
  o <- do.call(order, c(list(f[[sl]]), klic)); y <- numeric(nrow(d))
  zac <- uzly$y1[uzly$sloupec == sl]
  for (k in unique(f[[sl]])) { r <- o[f[[sl]][o] == k]; y[r] <- zac[k] - c(0, head(cumsum(d$n[r]), -1)) }
  y
}
yL <- umisti(1, list(f[[2]], f[[3]]))
yMl <- umisti(2, list(f[[1]], f[[3]])); yMr <- umisti(2, list(f[[3]], f[[1]]))
yR <- umisti(3, list(f[[2]], f[[1]]))
pas <- function(x0, x1, ya, yb, id, n = d$n, dopad = d$dopad) {
  t <- seq(0, 1, length.out = 40); s <- t^2 * (3 - 2 * t); do.call(rbind, lapply(seq_along(ya), function(i) {
    h <- ya[i] + (yb[i] - ya[i]) * s
    data.frame(x = c(x0 + (x1 - x0) * t, rev(x0 + (x1 - x0) * t)), y = c(h, rev(h - n[i])),
               id = paste(id, i), dopad = dopad[i]) }))
}
# vpravo tvoří pásy téhož řešení a dopadu jeden celek, aby mezi nimi ve vektorové kresbě nebyly švy
g <- interaction(d$reseni, d$dopad, drop = TRUE); prvni <- function(v) as.numeric(tapply(v, g, max))
pasy <- rbind(pas(1 + SIRKA, 2 - SIRKA, yL, yMl, "a"), pas(2 + SIRKA, 3 - SIRKA, prvni(yMr), prvni(yR), "b", as.numeric(tapply(d$n, g, sum)), as.character(tapply(d$dopad, g, `[`, 1))))
pasy$dopad <- factor(pasy$dopad, levels = DOPAD)
# Průhledné pásy se kreslí po dopadech (neúspěch dole, dlouhodobý úspěch nahoře). Kdyby se pořadí
# barev střídalo, měla by křížení pásů pokaždé jiný odstín a vypadala by jako skvrny.
pasy$id <- factor(pasy$id, levels = unique(pasy$id[order(-as.integer(pasy$dopad))]))
uzly$popis <- paste0(sub("^(.)", "\\U\\1", uzly$kat, perl = TRUE), " (", uzly$n, ")")
zlom <- c("Porušování pravidel a absence" = "Porušování\npravidel\na absence", "Potíže s prací v hodině" = "Potíže s prací\nv hodině", "Emoční výbuchy a sebedestruktivní chování" = "Emoční výbuchy\na sebedestruktivní\nchování", "Nerespektující komunikace" = "Nerespektující\nkomunikace", "Spolupráce s odborníky" = "Spolupráce\ns odborníky")
for (z in names(zlom)) uzly$popis <- sub(z, zlom[[z]], uzly$popis, fixed = TRUE)

p <- ggplot() +
  geom_polygon(data = pasy, aes(x, y, group = id, fill = dopad), alpha = 0.55) +
  geom_rect(data = uzly, aes(xmin = sloupec - SIRKA, xmax = sloupec + SIRKA, ymin = y0, ymax = y1), fill = ifelse(uzly$sloupec == 3, BARVY[uzly$kat], "#222222")) +
  geom_text(data = subset(uzly, sloupec == 1), aes(1 - SIRKA - 0.03, (y0 + y1) / 2, label = popis), hjust = 1, size = 3.7, lineheight = 0.95) +
  geom_label(data = subset(uzly, sloupec == 2), aes(2 + SIRKA + 0.02, (y0 + y1) / 2, label = popis), hjust = 0, size = 3.6,
             lineheight = 0.9, fill = "#FFFFFFE6", linewidth = 0, label.padding = unit(0.12, "lines")) +
  geom_text(data = subset(uzly, sloupec == 3), aes(3 + SIRKA + 0.03, (y0 + y1) / 2, label = sub(" (", "\n(", popis, fixed = TRUE)), hjust = 0, size = 3.7, lineheight = 0.95) +
  annotate("text", x = 1:3, y = 0.05 * N, label = c("Chování", "Řešení", "Popsaný dopad"), fontface = "bold", size = 4.1) +
  scale_fill_manual(values = BARVY, guide = "none") +
  scale_x_continuous(limits = c(0.13, 3.78), expand = c(0, 0)) +
  theme_void(base_size = 12) + theme(plot.background = element_rect(fill = "white", color = NA))
save_book_fig(file.path(FIG, "kap5_toky.png"), p, width = 7.2, height = 4.75, tisk = FALSE)
cat("OK: kap5_toky,", N, "kazuistik\n")
