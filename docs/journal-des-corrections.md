# Journal des corrections

Ce document recense les problèmes relevés dans le script initial (`legacy/ardl_original.R`) et dans la présentation, ainsi que les corrections apportées dans le dépôt.

## 1. Problèmes relevés et corrections

| # | Constat | Cause probable | Correction |
|---|---|---|---|
| 1 | `full_data` utilisé sans être défini (ligne 20) : le script s'arrête à cet endroit | Reste d'un découpage apprentissage/test abandonné | Découpage supprimé (jamais exploité) |
| 2 | Fenêtre d'apprentissage 1974T1 à 1985T4 et fenêtre de test 1985T3 à 1987T3 : chevauchement de 1985T3 et 1985T4 | Même cause | Supprimé |
| 3 | `auto_ardl()` exécuté sur l'échantillon d'apprentissage, résultat non stocké ni utilisé | Appel exploratoire | Sélection sur l'échantillon complet, résultat stocké (script 04) |
| 4 | Ordre codé en dur (3,0,3,3) alors que la présentation indique (3,1,3,2) | Ordre saisi à la main | Les deux ordres sont comparés par AIC et BIC ; l'ordre final est celui choisi par AIC |
| 5 | `ARDL` et `tseries` chargés deux fois ; `vars`, `ggplot2`, `sandwich`, `strucchange`, `dynlm` chargés sans usage ; `forecast` chargé en milieu de script | Accumulation | Dépendances réduites à six packages, tous utilisés |
| 6 | Test KPSS de IDE exécuté deux fois (lignes 42 et 43) | Doublon | Supprimé |
| 7 | `data('denmark')` ambigu : `ARDL` et `urca` fournissent chacun un jeu `denmark` (celui de `urca` comporte une variable supplémentaire, à vérifier dans `?urca::denmark`) | Deux packages attachés | Chargement avec `package = "ARDL"`, colonnes sélectionnées par nom |
| 8 | Stationnarité testée sur les niveaux seulement : l'absence de variable I(2) n'est pas démontrée | Analyse incomplète | Tests sur niveaux et différences premières (script 03) |
| 9 | KPSS « niveau » appliqué à des séries tendancielles | Option par défaut | Versions niveau et tendance, règle de décision explicite |
| 10 | Résultats contradictoires pour IDE (ADF : racine unitaire non rejetée, p = 0,49 ; KPSS : stationnarité non rejetée), mais IDE déclarée I(0) | Lecture du seul KPSS | Classée « non concluante » par la règle de décision |
| 11 | Pour le test aux bornes, seule une p-value est affichée alors que la décision standard repose sur les bornes critiques I(0) et I(1) | Présentation | Sorties complètes enregistrées dans `outputs/tables/` |
| 12 | Test de Breusch-Godfrey à l'ordre 1 seulement pour des données trimestrielles | Valeur par défaut | Ordres 1 et 4 |
| 13 | Rejet net de la normalité des résidus (Jarque-Bera, p < 0,0001) ; aucun test de stabilité alors que `strucchange` est chargé | Analyse incomplète | Ajout de OLS-CUSUM et du contrôle des racines autorégressives |
| 14 | La présentation indique 51 observations alors que 1974T1 à 1987T3 fait 55 trimestres | Erreur de comptage probable | Le script vérifie l'effectif |
| 15 | L'équation ARDL de la diapositive 18 ne garde que les coefficients significatifs : ce n'est pas le modèle estimé | Choix de présentation | Tous les coefficients sont exportés (`tbl04_coefficients.csv`) |
| 16 | Friedman, Engle et Granger, Johansen cités dans le texte mais absents de la bibliographie ; source des données non citée | Oubli | À corriger dans la présentation |
| 17 | Diapositive 25 : « F-statisti » (coquille) ; diapositive 5 : seuls `urca` et `ARDL` sont cités | Rédaction | À corriger dans la présentation |
| 18 | La présentation conclut que LRM est I(1) et IDE I(0) : après test des différences, l'ordre de LRM n'est pas établi (différence première non concluante) et IDE est classée I(1) avec le KPSS tendance | Tests sur les niveaux seulement, KPSS niveau pour IDE | Voir `tbl03_integration_summary.csv` ; à discuter dans l'exposé |

## 2. Cohérence entre les valeurs publiées

Calculs sur les valeurs arrondies de la présentation (pas une réestimation) :

| Vérification | Résultat |
|---|---|
| 1 − (0,3192 + 0,5326 − 0,2687) | 0,4169, cohérent avec le coefficient d'ajustement −0,41685 |
| 2,6202 / 0,41685 | 6,2857, identique à la constante de long terme publiée |
| −(0,5326 − 0,2687) | −0,2639, identique au coefficient de ΔLRM(t−1) |
| Coefficient de ΔLRM(t−2) | +0,2687, identique |
| Coefficient de ΔIBO(t−2) | +0,9947, opposé du coefficient de IBO(t−3) |
| R² ajusté avec n = 52, k = 13, R² = 0,988 | 0,9843 |
| Nombre de trimestres de 1974T1 à 1987T3 | 55 |

Le coefficient de ΔIDE(t−1) (−1,4079) est l'opposé de celui de IDE(t−2), ce qui correspond à un ordre 2 pour IDE. Par ailleurs, 0,9965 × 0,41685 = 0,4154 diffère de 0,6728 : la présence d'un retard de LRY (ordre 1) l'explique. Ces deux indices vont dans le sens de l'ARDL(3,1,3,2) de la présentation plutôt que de l'ordre (3,0,3,3) du script initial.

## 3. Points ouverts

* Le choix des cas 2 et 3 du test aux bornes n'est pas justifié dans le projet d'origine.
* La signification exacte des p-values du test aux bornes (borne I(0) ou I(1)) dépend de la version du package ; se reporter aux sorties complètes.

## 4. Résultats de la reproduction

Le code a été exécuté sous R 4.6.1 (voir `outputs/session_info.txt`). Sur les 36 valeurs de l'exposé comparées (`outputs/tables/tbl07_reproduction_check.csv`) :

* Tous les coefficients de l'ARDL, du modèle à correction d'erreur et du long terme, l'AIC, les R², les p-values du test aux bornes et des tests de diagnostic sont reproduits. L'ordre ARDL(3,1,3,2) de l'exposé est confirmé ; l'ordre (3,0,3,3) du script initial ne l'est pas (AIC −248,70 contre −251,03).
* Les statistiques ADF et KPSS, ainsi que les statistiques F du test aux bornes, présentent des écarts inférieurs à 0,01 avec l'exposé (par exemple −1,488 recalculé pour −1,48 annoncé) : les valeurs de l'exposé ont été tronquées au lieu d'être arrondies.
* La conclusion de l'exposé sur les ordres d'intégration n'est pas confirmée (voir ligne 18 et le README).

## 5. Limites

Voir `docs/methodologie.md`, section 8.
