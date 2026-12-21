# Modèle ARDL de la demande de monnaie au Danemark

Estimation d'un modèle autorégressif à retards échelonnés (ARDL) de la demande de monnaie à partir des données trimestrielles danoises (1974T1 à 1987T3), avec le logiciel R. Le projet suit l'approche du test aux bornes de Pesaran, Shin et Smith (2001).

Projet réalisé à l'École Nationale Supérieure de Génie Mathématique et Modélisation (ENSGMM, UNSTIM), année académique 2025-2026.

## 1. Présentation

On étudie la relation de court et de long terme entre la monnaie réelle, le revenu réel et deux taux d'intérêt. Les séries n'ont pas toutes le même ordre d'intégration, ce qui justifie le recours à un modèle ARDL et au test de cointégration aux bornes plutôt qu'aux approches d'Engle et Granger ou de Johansen.

## 2. Objectifs

1. Estimer un modèle ARDL de la demande de monnaie.
2. Tester l'existence d'une relation de long terme (cointégration).
3. Décrire la dynamique de court terme (modèle à correction d'erreur) et les coefficients de long terme.
4. Valider le modèle par des tests sur les résidus.

Hypothèses de départ : effet positif du revenu, effet négatif des taux d'intérêt, existence d'un équilibre de long terme.

## 3. Données et variables

Jeu de données `denmark` du paquet R `ARDL`, non recopié dans ce dépôt (voir `data/README.md`). Il contient 55 observations trimestrielles, de 1974T1 à 1987T3.

| Variable | Description |
|---|---|
| LRM | Logarithme de la monnaie réelle |
| LRY | Logarithme du revenu réel |
| IBO | Taux d'intérêt des obligations |
| IDE | Taux d'intérêt des dépôts |

## 4. Méthodologie

1. Représentation des séries en niveau et en différences premières.
2. Tests ADF et KPSS sur les niveaux et les différences premières (ordres d'intégration, absence de variable I(2)).
3. Choix des retards par le critère d'Akaike (AIC), estimation par moindres carrés ordinaires.
4. Test F aux bornes (cas 2 et 3).
5. Modèle à correction d'erreur et multiplicateurs de long terme.
6. Diagnostics : Breusch-Godfrey, Breusch-Pagan, Jarque-Bera, OLS-CUSUM, racines du polynôme autorégressif.

Le détail est dans `docs/methodologie.md`.

## 5. Principaux résultats

Tous les chiffres ci-dessous sont recalculés par le code du dépôt (tables dans `outputs/tables/`). Le fichier `outputs/tables/tbl07_reproduction_check.csv` les compare un à un aux valeurs de l'exposé.

**Stationnarité.** Aucune des quatre séries n'est stationnaire en niveau (ADF non rejeté, KPSS avec tendance rejeté). En différences premières, LRY, IBO et IDE sont stationnaires. Pour LRM, les tests sur la différence première sont non concluants (ADF urca : −2,77 pour une valeur critique à 5 % de −2,89 ; KPSS non rejeté) : l'absence d'intégration d'ordre 2 n'est donc pas établie pour LRM. Le statut de IDE dépend du test : le KPSS avec constante seule ne rejette pas la stationnarité, le KPSS avec tendance la rejette.

**Modèle retenu.** ARDL(3,1,3,2) choisi par l'AIC (−251,03 ; BIC −223,71), 52 observations utilisées, 13 paramètres, R² = 0,988 et R² ajusté = 0,9843. L'ordre (3,0,3,3) du script initial donne un AIC de −248,70. Le modèle suivant dans le classement, ARDL(3,1,3,3), n'est qu'à 0,91 point d'AIC.

**Cointégration.** Le test aux bornes rejette l'absence de relation de long terme aux deux cas testés.

| Cas | F | Borne I(0) à 5 % | Borne I(1) à 5 % |
|---|---|---|---|
| 2 | 5,117 | 2,775 | 3,660 |
| 3 | 6,206 | 3,224 | 4,354 |

**Correction d'erreur et long terme.** Le coefficient de correction d'erreur vaut −0,4169 (écart type 0,0806) : environ 42 % de l'écart à l'équilibre est corrigé à chaque trimestre. Les multiplicateurs de long terme sont :

| Variable | Estimation | Écart type |
|---|---|---|
| LRY | 0,996 | 0,124 |
| IBO | −4,538 | 0,520 |
| IDE | 2,892 | 0,995 |

**Diagnostics.** Pas d'autocorrélation (Breusch-Godfrey, p = 0,290 à l'ordre 1 et 0,341 à l'ordre 4), pas d'hétéroscédasticité (Breusch-Pagan, p = 0,973), modèle dynamiquement stable (plus petit module des racines : 1,27), paramètres stables (OLS-CUSUM, p = 0,960). La normalité des résidus est rejetée (Jarque-Bera = 85,2) : le graphique des résidus montre une valeur isolée d'environ 0,07, soit près de 3,8 fois l'écart type résiduel, vers la fin de 1984.

![Séries en niveau](outputs/figures/fig01_series_levels.png)

![Valeurs observées et ajustées](outputs/figures/fig03_observed_vs_fitted.png)

![Diagnostics des résidus](outputs/figures/fig04_residual_diagnostics.png)

## 6. Structure du dépôt

```
ardl-money-demand-denmark/
├── README.md
├── LICENSE
├── run_analysis.R              Exécute toute l'analyse
├── R/
│   ├── 00_packages.R           Paquets, paramètres, fonctions utilitaires
│   ├── 01_data_preparation.R
│   ├── 02_exploratory_analysis.R
│   ├── 03_stationarity_tests.R
│   ├── 04_ardl_estimation.R
│   ├── 05_cointegration_ecm.R
│   ├── 06_diagnostic_tests.R
│   └── 07_results_summary.R
├── data/README.md              Source des données
├── outputs/figures/            Figures
├── outputs/tables/             Tables
├── docs/                       Note méthodologique et journal des corrections
├── legacy/ardl_original.R      Script initial, conservé tel quel
└── presentation/               Exposé (PDF)
```

## 7. Prérequis

* R 4.1 ou plus récent.
* Paquets : `ARDL`, `tseries`, `urca`, `lmtest`, `strucchange`, `ggplot2` (version 3.4 ou plus récente).

## 8. Installation

```r
install.packages(c("ARDL", "tseries", "urca", "lmtest", "strucchange", "ggplot2"))
```

## 9. Reproduire l'analyse

1. Cloner le dépôt et ouvrir `ardl-money-demand-denmark.Rproj` dans RStudio.
2. Exécuter `source("run_analysis.R")`, ou `Rscript run_analysis.R` depuis la racine du projet.
3. Consulter `outputs/figures/`, `outputs/tables/` et `outputs/tables/tbl07_reproduction_check.csv`.

## 10. Auteur

Marius HOUNSOUNOU, élève ingénieur en 5e année, spécialité Modélisation Aléatoire, Statistique et Finance, ENSGMM, UNSTIM.

Encadrant : Dr Nicodème ATCHADE.


## 11. Références

* Pesaran, M. H., Shin, Y. et Smith, R. J. (2001). Bounds testing approaches to the analysis of level relationships. *Journal of Applied Econometrics*, 16(3), 289-326.
* Kripfganz, S. et Schneider, D. C. (2020). Response surface regressions for critical value bounds and approximate p-values in equilibrium correction models. *Oxford Bulletin of Economics and Statistics*, 82(6), 1456-1481.
* Natsiopoulos, K. et Tzeremes, N. G. (2022). ARDL, ECM and bounds-test for cointegration. Paquet R `ARDL`.
