# Exécute l'analyse complète dans l'ordre.
# Usage : ouvrir ardl-money-demand-denmark.Rproj puis exécuter ce fichier,
# ou lancer  Rscript run_analysis.R  depuis la racine du projet.
if (!file.exists("R/00_packages.R")) {
  stop("Lancer ce script depuis la racine du projet.", call. = FALSE)
}

scripts <- c("R/01_data_preparation.R", "R/02_exploratory_analysis.R",
             "R/03_stationarity_tests.R", "R/04_ardl_estimation.R",
             "R/05_cointegration_ecm.R", "R/06_diagnostic_tests.R",
             "R/07_results_summary.R")

for (s in scripts) {
  message("\n>>> ", s)
  tryCatch(source(s, local = new.env()),
           error = function(e) stop("Échec dans ", s, " : ", conditionMessage(e), call. = FALSE))
}
message("\nTerminé. Les résultats sont dans outputs/figures et outputs/tables.")
