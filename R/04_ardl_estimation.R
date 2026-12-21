# Sélection des retards par AIC, estimation du modèle ARDL final et comparaison

source("R/00_packages.R")
message("[04] Sélection des retards et estimation ARDL")

denmark_df <- load_object("denmark_df")
n_obs <- nrow(denmark_df)

selection <- auto_ardl(LRM ~ LRY + IBO + IDE, data = denmark_df,
                       max_order = CONFIG$max_order, selection = CONFIG$selection)
selected_order <- as.integer(unname(unlist(selection$best_order)))
message("Ordre retenu par ", CONFIG$selection, " : ARDL(",
        paste(selected_order, collapse = ","), ")")

top_orders <- safe_value(as.data.frame(utils::head(selection$top_orders, 20)), NULL)
if (!is.null(top_orders)) save_table(top_orders, "tbl04_top_orders")

fit_order <- function(ord) ardl(LRM ~ LRY + IBO + IDE, data = denmark_df, order = ord)

candidates <- list(selectionne = selected_order,
                   expose = as.integer(CONFIG$reference_order),
                   script_initial = as.integer(CONFIG$legacy_order))
comparison <- do.call(rbind, lapply(names(candidates), function(nm) {
  m <- fit_order(candidates[[nm]])
  data.frame(label = nm, order = paste0("ARDL(", paste(candidates[[nm]], collapse = ","), ")"),
             n_obs = stats::nobs(m), n_params = length(coef(m)),
             aic = AIC(m), bic = BIC(m), stringsAsFactors = FALSE)
}))
save_table(comparison, "tbl04_model_comparison")
print(comparison)

chosen_order <- if (!is.null(CONFIG$order_override)) as.integer(CONFIG$order_override) else selected_order
if (!identical(chosen_order, as.integer(CONFIG$reference_order))) {
  warning("L'ordre final ARDL(", paste(chosen_order, collapse = ","),
          ") diffère de celui de l'exposé, ARDL(",
          paste(CONFIG$reference_order, collapse = ","),
          "). Les coefficients ne coïncideront pas avec les diapositives.")
}

model_ardl <- fit_order(chosen_order)
s <- summary(model_ardl)
save_text(capture.output(print(s)), "ardl_summary")

f <- s$fstatistic
fit_metrics <- data.frame(
  order = paste0("ARDL(", paste(chosen_order, collapse = ","), ")"),
  n_obs = stats::nobs(model_ardl), n_params = length(coef(model_ardl)),
  aic = AIC(model_ardl), bic = BIC(model_ardl),
  r_squared = s$r.squared, adj_r_squared = s$adj.r.squared,
  f_statistic = unname(f[1]),
  f_pvalue = stats::pf(f[1], f[2], f[3], lower.tail = FALSE)
)
save_table(fit_metrics, "tbl04_fit_metrics")

ct <- as.data.frame(coef(s))
coef_table <- data.frame(term = rownames(ct), estimate = ct[, 1], std_error = ct[, 2],
                         t_value = ct[, 3], p_value = ct[, 4], row.names = NULL)
save_table(coef_table, "tbl04_coefficients")

# Valeurs observées et ajustées (dans l'échantillon)
res <- as.numeric(residuals(model_ardl))
fit <- as.numeric(fitted(model_ardl))
tt  <- tail(time_index(n_obs), length(res))
plot_df <- data.frame(time = rep(tt, 2),
                      series = rep(c("Observée", "Ajustée"), each = length(tt)),
                      value = c(fit + res, fit))
p <- ggplot(plot_df, aes(x = time, y = value, colour = series, linetype = series)) +
  geom_line(linewidth = 0.7) +
  scale_colour_manual(values = c("Observée" = "#1f4e79", "Ajustée" = "#c0504d")) +
  labs(title = paste0("LRM observée et ajustée, ", fit_metrics$order, " (dans l'échantillon)"),
       x = "Année", y = "LRM", colour = NULL, linetype = NULL) +
  theme_minimal(base_size = 11) + theme(legend.position = "bottom")
ggsave(file.path(PATHS$figures, "fig03_observed_vs_fitted.png"), p,
       width = 8, height = 4.5, dpi = 200)

save_object(model_ardl, "model_ardl")
save_object(chosen_order, "chosen_order")
