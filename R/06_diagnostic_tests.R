# Diagnostics sur les résidus et stabilité du modèle ARDL final.
# L'autocorrélation est testée à l'ordre 1 (script initial) et à l'ordre 4
# (données trimestrielles). Le test CUSUM et le contrôle des racines
# autorégressives sont ajoutés.
source("R/00_packages.R")
message("[06] Tests de diagnostic")

model_ardl <- load_object("model_ardl")
denmark_df <- load_object("denmark_df")
alpha <- CONFIG$alpha
res <- as.numeric(residuals(model_ardl))
tt  <- tail(time_index(nrow(denmark_df)), length(res))

as_row <- function(label, h0, test, note = "") {
  p <- as.numeric(test$p.value)[1]
  data.frame(test = label, h0 = h0, statistic = as.numeric(test$statistic)[1],
             p_value = p, reject_h0 = p < alpha, note = note, stringsAsFactors = FALSE)
}

rows <- list(
  as_row("Breusch-Godfrey, ordre 1", "absence d'autocorrélation",
         lmtest::bgtest(model_ardl, order = 1), "comme dans le script initial"),
  as_row("Breusch-Godfrey, ordre 4", "absence d'autocorrélation",
         lmtest::bgtest(model_ardl, order = 4, type = "F"), "version F, données trimestrielles"),
  as_row("Breusch-Pagan", "homoscédasticité", lmtest::bptest(model_ardl)),
  as_row("Jarque-Bera", "résidus normaux", tseries::jarque.bera.test(res))
)

# Stabilité dynamique : racines du polynôme autorégressif
cf <- coef(model_ardl)
ar_names <- names(cf)[grepl("^L\\(LRM, [0-9]+\\)$", names(cf))]
if (length(ar_names) > 0) {
  lag_no <- as.integer(gsub("[^0-9]", "", ar_names))
  phi <- cf[ar_names][order(lag_no)]
  min_root <- min(Mod(polyroot(c(1, -phi))))
  rows[[length(rows) + 1]] <- data.frame(
    test = "Plus petit module des racines AR",
    h0 = "toutes les racines hors du cercle unité",
    statistic = min_root, p_value = NA, reject_h0 = NA,
    note = ifelse(min_root > 1, "stable (module > 1)", "instable (module <= 1)"),
    stringsAsFactors = FALSE)
}

# Stabilité des paramètres : OLS-CUSUM
cusum <- tryCatch({
  y <- as.numeric(fitted(model_ardl)) + res
  X <- model.matrix(model_ardl)
  ef <- strucchange::efp(y ~ 0 + X, type = "OLS-CUSUM")
  with_png("fig05_cusum.png",
           plot(ef, main = "Test OLS-CUSUM de stabilité des paramètres",
                xlab = "Temps (échelle normalisée)", ylab = "Processus empirique"),
           width = 1800, height = 1200)
  strucchange::sctest(ef)
}, error = function(e) { message("CUSUM non calculé : ", conditionMessage(e)); NULL })
if (!is.null(cusum)) {
  rows[[length(rows) + 1]] <- as_row("OLS-CUSUM", "paramètres stables", cusum)
}

diag_table <- do.call(rbind, rows)
save_table(diag_table, "tbl06_diagnostic_tests")
print(diag_table)

# Graphiques des résidus
with_png("fig04_residual_diagnostics.png", {
  par(mfrow = c(2, 2), mar = c(4, 4, 3, 1))
  plot(tt, res, type = "l", xlab = "Année", ylab = "Résidu", main = "Résidus au cours du temps")
  abline(h = c(-2, 0, 2) * sd(res), lty = c(2, 1, 2), col = "grey40")
  acf(res, lag.max = 12, main = "Autocorrélation des résidus", xlab = "Retard", ylab = "ACF")
  hist(res, breaks = 12, freq = FALSE, main = "Histogramme des résidus",
       xlab = "Résidu", ylab = "Densité")
  curve(dnorm(x, mean(res), sd(res)), add = TRUE)
  qqnorm(res, main = "Diagramme quantile-quantile normal",
         xlab = "Quantiles théoriques", ylab = "Quantiles empiriques")
  qqline(res)
}, width = 2000, height = 1600)
