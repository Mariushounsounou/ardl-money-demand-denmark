# Paquets, paramètres globaux et fonctions utilitaires.


if (!dir.exists("R")) {
  stop("Lancer les scripts depuis la racine du projet.",
       call. = FALSE)
}

paquets_requis <- c("ARDL", "tseries", "urca", "lmtest", "strucchange", "ggplot2")

installes <- vapply(paquets_requis, requireNamespace, logical(1), quietly = TRUE)
if (!all(installes)) {
  manquants <- paquets_requis[!installes]
  stop("Paquet(s) manquant(s) : ", paste(manquants, collapse = ", "), ".\n",
       "Installation : install.packages(c(",
       paste0("\"", manquants, "\"", collapse = ", "), "))", call. = FALSE)
}

suppressPackageStartupMessages({
  library(ARDL)
  library(tseries)
  library(urca)
  library(lmtest)
  library(strucchange)
  library(ggplot2)
})

# Paramètres de l'analyse
CONFIG <- list(
  variables       = c("LRM", "LRY", "IBO", "IDE"),
  start           = c(1974, 1),
  frequency       = 4,
  expected_n      = 55L,            # 1974T1 à 1987T3 = 55 trimestres
  max_order       = 5L,             # retard maximal exploré par auto_ardl()
  selection       = "AIC",
  bounds_cases    = c(2, 3),        # cas présentés dans l'exposé
  ecm_case        = 3,              # constante libre, sans tendance
  alpha           = 0.05,
  reference_order = c(3, 1, 3, 2),  # ordre indiqué dans l'exposé
  legacy_order    = c(3, 0, 3, 3),  # ordre saisi dans le script initial
  order_override  = NULL            # ex. c(3, 1, 3, 2) pour imposer un ordre
)

PATHS <- list(
  figures = "outputs/figures",
  tables  = "outputs/tables",
  objects = "outputs/objects"
)
for (p in PATHS) dir.create(p, recursive = TRUE, showWarnings = FALSE)

# Fonctions utilitaires
save_object <- function(x, name) {
  saveRDS(x, file.path(PATHS$objects, paste0(name, ".rds")))
  invisible(x)
}

load_object <- function(name) {
  path <- file.path(PATHS$objects, paste0(name, ".rds"))
  if (!file.exists(path)) {
    stop("Objet '", name, "' introuvable. Exécuter d'abord les scripts précédents ",
         "(voir run_analysis.R).", call. = FALSE)
  }
  readRDS(path)
}

save_table <- function(df, name) {
  utils::write.csv(df, file.path(PATHS$tables, paste0(name, ".csv")), row.names = FALSE)
  invisible(df)
}

save_text <- function(lines, name) {
  writeLines(lines, file.path(PATHS$tables, paste0(name, ".txt")))
}

# Indice temporel en années décimales (1974.00, 1974.25, ...)
time_index <- function(n) {
  CONFIG$start[1] + (CONFIG$start[2] - 1) / CONFIG$frequency +
    (seq_len(n) - 1) / CONFIG$frequency
}

quarter_label <- function(ti) {
  year <- floor(ti + 1e-8)
  qtr  <- round((ti - year) * CONFIG$frequency) + 1
  sprintf("%dT%d", year, qtr)
}

# Évalue une expression et renvoie une valeur par défaut en cas d'erreur
safe_value <- function(expr, default = NA_real_) {
  tryCatch(expr, error = function(e) default)
}

# Ouvre un périphérique PNG, évalue le code graphique, puis le referme
with_png <- function(filename, expr, width = 2000, height = 1500, res = 200) {
  grDevices::png(file.path(PATHS$figures, filename),
                 width = width, height = height, res = res)
  on.exit(grDevices::dev.off(), add = TRUE)
  force(expr)
  invisible(NULL)
}
