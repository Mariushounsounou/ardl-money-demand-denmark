# Chargement et contrôle des données de demande de monnaie du Danemark.
# Source : jeu de données 'denmark' du paquet ARDL (non recopié dans le dépôt).
source("R/00_packages.R")
message("[01] Chargement et contrôle des données")

data_env <- new.env()
utils::data("denmark", package = "ARDL", envir = data_env)
if (!exists("denmark", envir = data_env)) {
  stop("Le jeu 'denmark' est introuvable dans le paquet ARDL.", call. = FALSE)
}
denmark_raw <- data_env$denmark

# Les paquets ARDL et urca contiennent chacun un jeu nommé 'denmark'.
# Le paquet est donc indiqué explicitement et les colonnes sont choisies par nom.
absent <- setdiff(CONFIG$variables, names(denmark_raw))
if (length(absent) > 0) {
  stop("Variable(s) absente(s) : ", paste(absent, collapse = ", "), call. = FALSE)
}
denmark_df <- as.data.frame(denmark_raw[, CONFIG$variables])

if (anyNA(denmark_df)) stop("Le jeu de données contient des valeurs manquantes.", call. = FALSE)
n_obs <- nrow(denmark_df)
if (n_obs != CONFIG$expected_n) {
  warning("Effectif attendu : ", CONFIG$expected_n, " (1974T1 à 1987T3), obtenu : ", n_obs, ".")
}

denmark_ts <- ts(denmark_df, start = CONFIG$start, frequency = CONFIG$frequency)
first_q <- start(denmark_ts)
last_q  <- end(denmark_ts)
message(sprintf("Échantillon : %dT%d à %dT%d, %d observations trimestrielles",
                first_q[1], first_q[2], last_q[1], last_q[2], n_obs))

save_object(denmark_df, "denmark_df")
save_object(denmark_ts, "denmark_ts")

save_table(data.frame(
  first_period = sprintf("%dT%d", first_q[1], first_q[2]),
  last_period  = sprintf("%dT%d", last_q[1], last_q[2]),
  n_obs        = n_obs,
  n_variables  = ncol(denmark_df)
), "tbl01_sample_description")

first_rows <- cbind(period = quarter_label(time_index(n_obs))[1:6],
                    round(denmark_df[1:6, ], 2))
save_table(first_rows, "tbl01_first_rows")
