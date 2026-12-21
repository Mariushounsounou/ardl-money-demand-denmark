# Test aux bornes de Pesaran, Shin et Smith, modèle à correction d'erreur (ECM)
# et multiplicateurs de long terme.
# Le test aux bornes suppose l'absence de variable I(2) (script 03) et des
# résidus non autocorrélés (script 06). La décision s'appuie sur les bornes
# critiques I(0) et I(1), pas uniquement sur la p-value.
source("R/00_packages.R")
message("[05] Test aux bornes, ECM et long terme")

model_ardl <- load_object("model_ardl")

run_bounds <- function(case) {
  tryCatch(bounds_f_test(model_ardl, case = case, alpha = CONFIG$alpha),
           error = function(e) bounds_f_test(model_ardl, case = case))
}

extract_bound <- function(txt, label) {
  m <- regmatches(txt, regexec(paste0(label, " = ([0-9.]+)"), txt))[[1]]
  if (length(m) == 2) as.numeric(m[2]) else NA_real_
}

bounds_rows <- lapply(CONFIG$bounds_cases, function(cs) {
  res <- run_bounds(cs)
  out_txt <- capture.output(print(res))
  save_text(out_txt, paste0("bounds_test_case", cs))
  txt <- paste(out_txt, collapse = " ")
  data.frame(case = cs,
             f_statistic = as.numeric(res$statistic)[1],
             lower_bound_I0 = extract_bound(txt, "Lower-bound I\\(0\\)"),
             upper_bound_I1 = extract_bound(txt, "Upper-bound I\\(1\\)"),
             p_value = as.numeric(res$p.value)[1],
             k = safe_value(unname(res$null.value["k"])))
})
bounds_table <- do.call(rbind, bounds_rows)
save_table(bounds_table, "tbl05_bounds_tests")
print(bounds_table)

# Modèle à correction d'erreur
model_ecm <- recm(model_ardl, case = CONFIG$ecm_case)
s_ecm <- summary(model_ecm)
save_text(capture.output(print(s_ecm)), "ecm_summary")
ct <- as.data.frame(coef(s_ecm))
ecm_table <- data.frame(term = rownames(ct), estimate = ct[, 1], std_error = ct[, 2],
                        t_value = ct[, 3], p_value = ct[, 4], row.names = NULL)
save_table(ecm_table, "tbl05_ecm_coefficients")

# Contrôle de cohérence : le coefficient du terme de correction d'erreur doit
# valoir -(1 - somme des coefficients autorégressifs de l'ARDL).
cf <- coef(model_ardl)
ar_terms <- grepl("^L\\(LRM, [0-9]+\\)$", names(cf))
ect_from_ardl <- -(1 - sum(cf[ar_terms]))
ect_row <- grep("^ect", ecm_table$term, ignore.case = TRUE)
ect_from_recm <- if (length(ect_row) == 1) ecm_table$estimate[ect_row] else NA_real_
save_table(data.frame(ect_from_recm = ect_from_recm, ect_from_ardl = unname(ect_from_ardl),
                      abs_difference = abs(ect_from_recm - ect_from_ardl)),
           "tbl05_ect_check")

# Multiplicateurs de long terme (écarts types par la méthode delta)
lr <- multipliers(model_ardl)
save_table(as.data.frame(lr), "tbl05_long_run_multipliers")
print(lr)

save_object(model_ecm, "model_ecm")
