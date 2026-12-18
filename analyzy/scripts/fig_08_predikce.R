# Figura oddílu 8.6: predikce dopadu jazykovým modelem.
# Hodnoty VÝHRADNĚ z manifestu kap8_predikce_cisla.csv (zapisuje ho skript
# 29_predikce_offline.py z odpovědí modelů v data/processed/k3_predikce_raw.csv,
# které pořídil běh 26_k3_predikce_llm.py). Výstup (vystupy/obrazky/): kap8_predikce {png,pdf}.
# Barvy: model = PdF oranžová (GRAFICKY-MANUAL: AI = oranžová), tipování = šedá.
#
# Obrázek srovnává model s tipováním nejčastějšího výsledku VŽDY NA TÉŽE MNOŽINĚ kazuistik,
# a to ve dvou mírách: prostá přesnost a vyvážená přesnost (shodně s tabulkou 8.4).

# ── Parametry ────────────────────────────────────────────────────────────────
# Primární model (v grafu nahoře). Manifest kap8_predikce_cisla.csv pro něj klíč nemá,
# proto je zapsán zde. Plyne z výběru modelu na validační množině (kritérium: nejvyšší
# vyvážená přesnost; popis v oddílu 8.6). Při jiném výběru změnit zde.
PRIMARNI_MODEL <- "kimi_k3"
# Názvy modelů v grafu: klíče manifestu nesou slug (tečka → podtržítko), proto se
# mapují výslovně, shodně s tabulkou 8.4 (glm-5.3, ne glm-5-3). Neznámý model = chyba.
JMENA <- c(kimi_k3 = "kimi-k3", glm_5_3 = "glm-5.3")

SCR <- tryCatch(dirname(sys.frame(1)$ofile), error = function(e) getwd())
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"), mustWork = FALSE)
TAB <- normalizePath(file.path(SCR, "..", "..", "vystupy", "tabulky"), mustWork = FALSE)
man <- read.csv(file.path(TAB, "kap8_predikce_cisla.csv"), encoding = "UTF-8")
val <- function(k) {
  v <- man$value[man$metric == k]
  if (length(v) != 1) stop("V manifestu chybí klíč: ", k)
  v
}
cz <- function(x) format(x, decimal.mark = ",")

modely <- unique(sub("^predikce_(.+)_zero_shot_.*$", "\\1",
                     grep("_zero_shot_a12_bal_acc$", man$metric, value = TRUE)))
stopifnot(length(modely) >= 1)
chybi <- setdiff(modely, names(JMENA))
if (length(chybi) > 0) stop("Model bez názvu pro graf (doplň JMENA): ", paste(chybi, collapse = ", "))
prim <- PRIMARNI_MODEL
stopifnot(prim %in% modely)

# srovnání v pořadí řádků tabulky 8.4: primární model vůči oběma anotátorkám a vůči
# jejich shodě, ostatní modely jen vůči shodě; ke každému tipování na téže množině
TIP <- c(a12 = "predikce_majorita_podil", a2 = "predikce_majorita_a2_podil",
         konsenzus = "predikce_majorita_konsenzus_podil")
POPIS <- c(a12 = "vůči A12", a2 = "vůči A2", konsenzus = "vůči shodě obou")
srov <- c(lapply(c("a12", "a2", "konsenzus"), function(r) list(m = prim, ref = r)),
          lapply(setdiff(modely, prim), function(m) list(m = m, ref = "konsenzus")))
radky <- do.call(rbind, lapply(srov, function(s) {
  pre <- paste0("predikce_", s$m, "_zero_shot_", s$ref)
  lab <- paste0(JMENA[[s$m]], " (", POPIS[[s$ref]], ")")
  rbind(
    data.frame(lab = lab, metrika = "prostá přesnost", kdo = c("model", "tipování"),
               hodnota = c(val(paste0(pre, "_acc")), val(TIP[[s$ref]]))),
    data.frame(lab = lab, metrika = "vyvážená přesnost", kdo = c("model", "tipování"),
               hodnota = c(val(paste0(pre, "_bal_acc")),
                           val("predikce_majorita_konsenzus_bal_acc"))))
}))
radky$lab <- factor(radky$lab, levels = rev(unique(radky$lab)))
radky$kdo <- factor(radky$kdo, levels = c("model", "tipování"))
LEG <- c(model = "jazykový model", `tipování` = "tipování nejčastějšího výsledku")
# Značky modelu a tipování leží v prosté přesnosti těsně u sebe, proto jsou svisle
# rozsazené (model výš, tipování níž) a každá nese svou hodnotu v procentech.
radky$y0 <- as.integer(radky$lab)
radky$yy <- radky$y0 + ifelse(radky$kdo == "model", 0.17, -0.17)
radky$popisek <- paste0(cz(round(100 * radky$hodnota)), " %")
pA <- ggplot(radky, aes(100 * hodnota, yy)) +
  geom_point(aes(color = kdo, shape = kdo), size = 3.2) +
  geom_text(aes(label = popisek, color = kdo), hjust = 0, nudge_x = 3.5, size = 2.9,
            show.legend = FALSE) +
  scale_y_continuous(breaks = seq_along(levels(radky$lab)), labels = levels(radky$lab),
                     expand = expansion(add = 0.5)) +
  scale_color_manual(values = c(model = PED_ORANGE, `tipování` = GREY_TEXT),
                     labels = LEG, name = NULL) +
  scale_shape_manual(values = c(model = 16, `tipování` = 15), labels = LEG, name = NULL) +
  scale_x_continuous(limits = c(0, 100), breaks = seq(0, 100, 25),
                     labels = function(x) paste0(cz(x), " %")) +
  labs(x = NULL, y = NULL) +
  facet_wrap(~ metrika, nrow = 1) +
  theme_book_h() +
  theme(legend.position = "top", strip.text = element_text(color = "black", face = "bold"),
        panel.spacing.x = grid::unit(2.2, "lines"))
save_book_fig(file.path(FIG, "kap8_predikce.png"), pA, width = 8, height = 3.6)
cat("OK: kap8_predikce →", FIG, "\n")
