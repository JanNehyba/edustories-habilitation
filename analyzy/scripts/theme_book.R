# Jednotné téma a palety figur knihy — implementace kniha/GRAFICKY-MANUAL.md.
# Použití: source(file.path(dirname(sys.frame(1)$ofile), "theme_book.R"))
# nebo source("theme_book.R") při spuštění z analyzy/scripts/.
# KLÍČOVÉ PRAVIDLO: učitel/lidské = MUNI modrá, AI/LLM = PdF oranžová.
# APA 7 (apastyle.apa.org, Figure setup): bezpatkové písmo 8 až 14 bodů, popsané osy, legenda uvnitř
# obrázku, barva doplněná tvarem nebo popiskem. Grafy se proto kreslí rovnou v šířce sazby (SIRKA),
# takže velikost písma v kódu je velikost v tištěné knize.

suppressPackageStartupMessages(library(ggplot2))

MUNI_BLUE  <- "#0000DC"   # učitel / lidské / základ knihy
PED_ORANGE <- "#FF7300"   # AI / LLM / generované
GREY_TEXT  <- "#666666"   # chybění, vyřazené, limity
GREY_LINE  <- "#B8B8B8"
GREY_FILL  <- "#EFEFEF"

PAL_ZDROJ <- c(
  "Učitel" = MUNI_BLUE,
  "AI"          = PED_ORANGE
)
PAL_KAMPANE <- c(K1 = "#003366", K2 = "#3366CC", K3 = "#99BBEE")

SIRKA <- 5.79   # šířka sazby knihy v palcích (14,7 cm)
BOD <- function(b) b / ggplot2::.pt   # velikost geom_text zadaná v bodech
cz_cislo <- function(x, ...) gsub("-", "\u2212", format(x, decimal.mark = ",", trim = TRUE, ...), fixed = TRUE)
podil_n <- function(podil, n) sprintf("'%.0f %% ('*italic(n)*' = %d)'", 100 * podil, n)   # pro parse = TRUE
# názvy řešení v obrázcích se shodují s textem a tabulkami knihy; doslovné znění kódů je v příloze A.2
nazev_reseni <- function(x) { x <- as.character(x); x[x == "(Kázeňské) Tresty"] <- "Kázeňské tresty"; x[x == "Podpora"] <- "Podpora žáka"; x }
# jednotná stupnice pro grafy s barevnými poli (podíly i počty od lidí)
modra_stupnice <- function(limits = c(0, NA)) scale_fill_gradientn(colours = c("#F3F4FB", "#BFC2F6", "#7277EE", MUNI_BLUE), limits = limits, guide = "none")

theme_book <- function(base_size = 10) {
  theme_minimal(base_size = base_size, base_family = "Helvetica") +
    theme(
      panel.grid.minor   = element_blank(),
      panel.grid.major.y = element_line(color = GREY_FILL),
      panel.grid.major.x = element_blank(),
      axis.text  = element_text(color = "black", size = base_size - 1.5),
      axis.title = element_text(color = "black", size = base_size - 0.5),
      strip.text = element_text(color = "black", size = base_size - 0.5),
      legend.title = element_text(size = base_size - 1),
      legend.text  = element_text(size = base_size - 1),
      plot.title = element_blank(),      # nadpis nese popisek v knize
      plot.subtitle = element_blank(),
      plot.background  = element_rect(fill = "white", color = NA),
      panel.background = element_rect(fill = "white", color = NA)
    )
}

# horizontální grafy (kategorie na ose y): mřížka po x
theme_book_h <- function(base_size = 10) {
  theme_book(base_size) +
    theme(panel.grid.major.y = element_blank(),
          panel.grid.major.x = element_line(color = GREY_FILL))
}

# čtení manifestu čísel (jediný povolený zdroj hodnot figur)
read_manifest <- function(name) {
  p <- file.path(dirname(sys.frames()[[1]]$ofile %||% "."), "..", "..",
                 "vystupy", "tabulky", paste0(name, ".csv"))
  if (!file.exists(p)) p <- file.path("..", "..", "vystupy", "tabulky", paste0(name, ".csv"))
  df <- read.csv(p, encoding = "UTF-8")
  setNames(df$value, df$metric)
}
`%||%` <- function(a, b) if (is.null(a)) b else a

# uložení: PDF (vektor, sazba) + PNG 300 dpi (náhled/companion); cairo kvůli unicode
# tisk = TRUE: šířka se srovná na šířku sazby a výška ve stejném poměru; tisk = FALSE jen pro obrázky,
# které mají v knize vlastní šířku nebo zmenšení a písmo si hlídají samy
save_book_fig <- function(path_png, plot, width = SIRKA, height = 3.2, tisk = TRUE) {
  if (tisk) { height <- height * SIRKA / width; width <- SIRKA }
  ggsave(path_png, plot, width = width, height = height, dpi = 300,
         bg = "white", type = "cairo")
  ggsave(sub("\\.png$", ".pdf", path_png), plot, width = width,
         height = height, bg = "white", device = grDevices::cairo_pdf)
  invisible(path_png)
}
