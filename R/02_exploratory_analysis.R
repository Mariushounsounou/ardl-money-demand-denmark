# Statistiques descriptives et graphiques des séries (niveaux et différences).
source("R/00_packages.R")
message("[02] Analyse exploratoire")

denmark_df <- load_object("denmark_df")
vars  <- CONFIG$variables
n_obs <- nrow(denmark_df)

desc <- data.frame(
  variable = vars,
  n        = n_obs,
  mean     = unname(vapply(denmark_df[, vars], mean, numeric(1))),
  sd       = unname(vapply(denmark_df[, vars], sd, numeric(1))),
  min      = unname(vapply(denmark_df[, vars], min, numeric(1))),
  max      = unname(vapply(denmark_df[, vars], max, numeric(1)))
)
save_table(desc, "tbl02_descriptive_statistics")

plot_series <- function(df, time, title, filename) {
  long_df <- data.frame(
    time     = rep(time, times = length(vars)),
    variable = factor(rep(vars, each = length(time)), levels = vars),
    value    = as.vector(as.matrix(df[, vars]))
  )
  p <- ggplot(long_df, aes(x = time, y = value)) +
    geom_line(linewidth = 0.6, colour = "#1f4e79") +
    facet_wrap(~variable, scales = "free_y", ncol = 2) +
    labs(title = title, x = "Année", y = NULL) +
    theme_minimal(base_size = 11)
  ggsave(file.path(PATHS$figures, filename), p, width = 8, height = 5.5, dpi = 200)
}

plot_series(denmark_df, time_index(n_obs),
            "Séries en niveau (1974T1 à 1987T3)",
            "fig01_series_levels.png")

diff_df <- as.data.frame(lapply(denmark_df[, vars], diff))
plot_series(diff_df, time_index(n_obs)[-1],
            "Séries en différences premières",
            "fig02_series_first_differences.png")
