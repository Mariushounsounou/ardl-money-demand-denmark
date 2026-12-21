# Comparaison des résultats recalculés avec les valeurs de l'exposé, et
# enregistrement de l'environnement de calcul.
# Les valeurs de l'exposé ont été saisies telles qu'affichées dans le PDF. Elles
# semblent tronquées plutôt qu'arrondies (par exemple -1,48 pour -1,488) : une
# valeur est donc déclarée reproduite si l'écart est inférieur à une unité du
# dernier chiffre affiché. Les coefficients ne sont comparés que si le modèle
# final a le même ordre que celui de l'exposé.
source("R/00_packages.R")
message("[07] Synthèse et comparaison avec l'exposé")

rd <- function(name) utils::read.csv(file.path(PATHS$tables, paste0(name, ".csv")),
                                     stringsAsFactors = FALSE)
ur <- rd("tbl03_unit_root_tests")
fm <- rd("tbl04_fit_metrics")
cf <- rd("tbl04_coefficients")
bd <- rd("tbl05_bounds_tests")
lr <- rd("tbl05_long_run_multipliers")
ec <- rd("tbl05_ecm_coefficients")
dg <- rd("tbl06_diagnostic_tests")
chosen_order <- load_object("chosen_order")
same_order <- identical(as.integer(chosen_order), as.integer(CONFIG$reference_order))

first_or_na <- function(x) if (length(x) >= 1) x[1] else NA_real_
ur_get <- function(v, test, col) first_or_na(ur[[col]][ur$variable == v &
            ur$transformation == "niveau" & ur$test == test])
coef_get <- function(term) first_or_na(cf$estimate[cf$term == term])
lr_get <- function(term) first_or_na(lr[[2]][lr[[1]] == term])
diag_get <- function(prefix) first_or_na(dg$p_value[startsWith(dg$test, prefix)])

check <- function(item, reported, digits, recomputed, kind = "egal", needs_same_order = FALSE) {
  recomputed <- suppressWarnings(as.numeric(recomputed))
  status <- if (needs_same_order && !same_order) {
    "non comparable (ordre du modèle différent)"
  } else if (is.na(recomputed)) {
    "non calculé"
  } else if (kind == "inferieur") {
    if (recomputed < reported) "reproduit" else "différent"
  } else {
    if (abs(recomputed - reported) <= 10^(-digits) + 1e-9) "reproduit" else "différent"
  }
  data.frame(item = item, reported = reported, recomputed = recomputed, status = status,
             stringsAsFactors = FALSE)
}

adf <- "ADF tseries (constante et tendance)"
kps <- "KPSS niveau"
rows <- list(
  check("Statistique ADF LRM", -1.48, 2, ur_get("LRM", adf, "statistic")),
  check("p-value ADF LRM", 0.78, 2, ur_get("LRM", adf, "p_value")),
  check("Statistique ADF LRY", -2.66, 2, ur_get("LRY", adf, "statistic")),
  check("p-value ADF LRY", 0.30, 2, ur_get("LRY", adf, "p_value")),
  check("Statistique ADF IBO", -1.76, 2, ur_get("IBO", adf, "statistic")),
  check("p-value ADF IBO", 0.66, 2, ur_get("IBO", adf, "p_value")),
  check("Statistique ADF IDE", -2.19, 2, ur_get("IDE", adf, "statistic")),
  check("p-value ADF IDE", 0.49, 2, ur_get("IDE", adf, "p_value")),
  check("Statistique KPSS LRM", 0.78, 2, ur_get("LRM", kps, "statistic")),
  check("Statistique KPSS LRY", 0.87, 2, ur_get("LRY", kps, "statistic")),
  check("Statistique KPSS IBO", 0.48, 2, ur_get("IBO", kps, "statistic")),
  check("Statistique KPSS IDE", 0.24, 2, ur_get("IDE", kps, "statistic")),
  check("p-value KPSS IBO", 0.04, 2, ur_get("IBO", kps, "p_value")),
  check("AIC du modèle final", -251.0259, 4, fm$aic, needs_same_order = TRUE),
  check("R carré", 0.988, 3, fm$r_squared, needs_same_order = TRUE),
  check("R carré ajusté", 0.9843, 4, fm$adj_r_squared, needs_same_order = TRUE),
  check("ARDL constante", 2.6202, 4, coef_get("(Intercept)"), needs_same_order = TRUE),
  check("ARDL L(LRM,1)", 0.3192, 4, coef_get("L(LRM, 1)"), needs_same_order = TRUE),
  check("ARDL L(LRM,2)", 0.5326, 4, coef_get("L(LRM, 2)"), needs_same_order = TRUE),
  check("ARDL L(LRM,3)", -0.2687, 4, coef_get("L(LRM, 3)"), needs_same_order = TRUE),
  check("ARDL LRY", 0.6728, 4, coef_get("LRY"), needs_same_order = TRUE),
  check("ARDL IBO", -1.0785, 4, coef_get("IBO"), needs_same_order = TRUE),
  check("ARDL L(IBO,3)", -0.9947, 4, coef_get("L(IBO, 3)"), needs_same_order = TRUE),
  check("ARDL L(IDE,2)", 1.4079, 4, coef_get("L(IDE, 2)"), needs_same_order = TRUE),
  check("F aux bornes, cas 2", 5.11, 2, first_or_na(bd$f_statistic[bd$case == 2]), needs_same_order = TRUE),
  check("p-value aux bornes, cas 2", 0.0044, 4, first_or_na(bd$p_value[bd$case == 2]), needs_same_order = TRUE),
  check("F aux bornes, cas 3", 6.20, 2, first_or_na(bd$f_statistic[bd$case == 3]), needs_same_order = TRUE),
  check("p-value aux bornes, cas 3", 0.0041, 4, first_or_na(bd$p_value[bd$case == 3]), needs_same_order = TRUE),
  check("Coefficient de correction d'erreur", -0.41685, 5, first_or_na(ec$estimate[grepl("^ect", ec$term, ignore.case = TRUE)]), needs_same_order = TRUE),
  check("Constante de long terme", 6.2857, 4, lr_get("(Intercept)"), needs_same_order = TRUE),
  check("Long terme LRY", 0.9965, 4, lr_get("LRY"), needs_same_order = TRUE),
  check("Long terme IBO", -4.5381, 4, lr_get("IBO"), needs_same_order = TRUE),
  check("Long terme IDE", 2.8915, 4, lr_get("IDE"), needs_same_order = TRUE),
  check("p-value Breusch-Godfrey (ordre 1)", 0.2901, 4, diag_get("Breusch-Godfrey, ordre 1"), needs_same_order = TRUE),
  check("p-value Breusch-Pagan", 0.973, 3, diag_get("Breusch-Pagan"), needs_same_order = TRUE),
  check("p-value Jarque-Bera (annoncée < 0,0001)", 1e-4, 4, diag_get("Jarque-Bera"),
        kind = "inferieur", needs_same_order = TRUE)
)
reproduction <- do.call(rbind, rows)
save_table(reproduction, "tbl07_reproduction_check")
print(reproduction)
message("Répartition des statuts :"); print(table(reproduction$status))

writeLines(capture.output(sessionInfo()), "outputs/session_info.txt")
