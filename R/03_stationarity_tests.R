# Tests ADF et KPSS sur les niveaux et sur les différences premières, pour
# déterminer les ordres d'intégration et vérifier l'absence de variable I(2).

source("R/00_packages.R")
message("[03] Tests de stationnarité")

denmark_df <- load_object("denmark_df")
vars  <- CONFIG$variables
alpha <- CONFIG$alpha

T_ADF   <- "ADF tseries (constante et tendance)"
T_KPSS1 <- "KPSS niveau"
T_KPSS2 <- "KPSS tendance"

adf_tseries <- function(x) {
  r <- suppressWarnings(tseries::adf.test(x))
  list(stat = unname(r$statistic), p = r$p.value, lags = unname(r$parameter))
}

kpss_tseries <- function(x, null) {
  r <- suppressWarnings(tseries::kpss.test(x, null = null))
  list(stat = unname(r$statistic), p = r$p.value, lags = unname(r$parameter))
}

adf_urca <- function(x, type) {
  r <- urca::ur.df(x, type = type, lags = 4, selectlags = "AIC")
  list(stat = unname(r@teststat[1, 1]), crit = unname(r@cval[1, "5pct"]),
       lags = unname(r@lags))
}

test_one_series <- function(x, variable, transformation) {
  urca_type <- if (transformation == "niveau") "trend" else "drift"
  urca_name <- if (transformation == "niveau") "ADF urca tendance (retards AIC)" else
    "ADF urca constante (retards AIC)"
  a  <- adf_tseries(x)
  kl <- kpss_tseries(x, "Level")
  kt <- kpss_tseries(x, "Trend")
  u  <- adf_urca(x, urca_type)

  out <- data.frame(
    variable       = variable,
    transformation = transformation,
    test           = c(T_ADF, T_KPSS1, T_KPSS2, urca_name),
    h0             = c("racine unitaire", "stationnarité", "stationnarité autour d'une tendance",
                       "racine unitaire"),
    statistic      = c(a$stat, kl$stat, kt$stat, u$stat),
    p_value        = c(a$p, kl$p, kt$p, NA),
    critical_5pct  = c(NA, NA, NA, u$crit),
    lags           = c(a$lags, kl$lags, kt$lags, u$lags),
    stringsAsFactors = FALSE
  )
  out$reject_h0 <- ifelse(is.na(out$p_value), out$statistic < out$critical_5pct,
                          out$p_value < alpha)
  out$suggests <- ifelse(out$h0 == "racine unitaire",
                         ifelse(out$reject_h0, "stationnaire", "racine unitaire non rejetée"),
                         ifelse(out$reject_h0, "non stationnaire", "stationnarité non rejetée"))
  out$p_value_is_table_bound <- !is.na(out$p_value) &
    (out$p_value <= 0.01 | out$p_value >= 0.10) & grepl("KPSS", out$test)
  out
}

results <- do.call(rbind, lapply(vars, function(v) {
  rbind(test_one_series(denmark_df[[v]], v, "niveau"),
        test_one_series(diff(denmark_df[[v]]), v, "différence première"))
}))
rownames(results) <- NULL
save_table(results, "tbl03_unit_root_tests")

# Règle de décision : une série est dite stationnaire si l'ADF rejette H0 et que
# le KPSS ne la rejette pas ; non stationnaire dans le cas inverse ; sinon le
# résultat est non concluant (ADF et KPSS rejettent tous deux, ou aucun ne rejette).
# Niveaux : ADF avec tendance et KPSS tendance. Différences : ADF avec constante
# (urca) et KPSS niveau.
decide <- function(adf_reject, kpss_reject) {
  if (isTRUE(adf_reject) && !isTRUE(kpss_reject)) return("stationnaire")
  if (!isTRUE(adf_reject) && isTRUE(kpss_reject)) return("non stationnaire")
  "non concluant"
}
pick <- function(v, transf, test) {
  results$reject_h0[results$variable == v & results$transformation == transf &
                      results$test == test]
}

summary_rows <- lapply(vars, function(v) {
  niv <- decide(pick(v, "niveau", T_ADF), pick(v, "niveau", T_KPSS2))
  dif <- decide(pick(v, "différence première", "ADF urca constante (retards AIC)"),
                pick(v, "différence première", T_KPSS1))
  ordre <- if (niv == "stationnaire") {
    "I(0)"
  } else if (niv == "non stationnaire" && dif == "stationnaire") {
    "I(1)"
  } else if (niv == "non stationnaire") {
    "I(2) ou plus non exclu"
  } else if (dif == "stationnaire") {
    "I(0) ou I(1), tests en désaccord sur les niveaux"
  } else {
    "non concluant"
  }
  data.frame(variable = v, levels_decision = niv, differences_decision = dif,
             integration_order = ordre, stringsAsFactors = FALSE)
})
integration_summary <- do.call(rbind, summary_rows)
save_table(integration_summary, "tbl03_integration_summary")
save_object(integration_summary, "integration_summary")

if (any(grepl("I\\(2\\)", integration_summary$integration_order))) {
  warning("Une variable I(2) ne peut pas être exclue : la validité du test aux bornes est à discuter.")
}
print(integration_summary)
