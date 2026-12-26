# Balíčky pro čtyři notebooky a obrázky. Verze určuje snímek CRAN v runtime.txt,
# který odpovídá zámku analyzy/renv.lock (doporučené balíčky jsou součástí R 4.6.1).
balicky <- c(
  "dplyr", "tidyr", "readr", "stringr", "readxl",  # čtení a příprava dat
  "ggplot2",                                        # obrázky
  "lme4", "lmerTest", "ordinal",                    # smíšené modely
  "irr", "irrCAC", "digest",                        # míry shody a kontrolní součty
  "knitr", "rmarkdown",                             # sestavení notebooků
  "RhpcBLASctl"                                     # počet vláken (viz .binder/start)
)
install.packages(balicky)
chybi <- setdiff(balicky, rownames(installed.packages()))
if (length(chybi)) stop("Nenainstalovalo se: ", paste(chybi, collapse = ", "))
