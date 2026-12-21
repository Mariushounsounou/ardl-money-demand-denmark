# Note méthodologique : modèle ARDL de la demande de monnaie au Danemark

Ce document explique la démarche suivie dans le dépôt. Il distingue ce qui relève de la théorie, de ce que le code calcule, et de ce qui reste une hypothèse. Les résultats chiffrés sont dans le README et dans `outputs/tables/`.

## 1. Contexte

La demande de monnaie réelle dépend en théorie de l'activité (le revenu, qui augmente les besoins de transaction) et du coût d'opportunité de détention de monnaie (les taux d'intérêt). Le projet d'origine pose : effet positif du revenu, effet négatif des taux, existence d'un équilibre de long terme. Remarque : un taux de dépôt peut aussi être vu comme le rendement de la monnaie elle même, ce qui rend le signe attendu de IDE discutable. C'est une hypothèse d'interprétation, non testée ici.

## 2. Données et variables

Jeu de données `denmark` du package R `ARDL` : LRM (log de la monnaie réelle), LRY (log du revenu réel), IBO (taux obligataire), IDE (taux de dépôt). Fréquence trimestrielle, 1974T1 à 1987T3, soit 55 observations (13 années complètes plus 3 trimestres). La présentation d'origine indique 51 observations : cette valeur ne correspond pas à la période annoncée. Les définitions exactes des variables sont à vérifier dans `?ARDL::denmark`.

## 3. Modèle ARDL

Pour une variable dépendante y_t et k régresseurs x_{j,t} :

y_t = α + Σ_{i=1..p} λ_i y_{t-i} + Σ_{j=1..k} Σ_{m=0..q_j} β_{j,m} x_{j,t-m} + ε_t

où α est la constante, λ_i les coefficients autorégressifs (p retards), β_{j,m} les coefficients du régresseur j au retard m, et ε_t l'erreur. Le modèle est estimé par moindres carrés ordinaires. Les ordres (p, q_1, ..., q_k) sont choisis par minimisation de l'AIC. Conséquence à connaître : l'inférence est ensuite faite comme si l'ordre était connu, ce qui ignore l'incertitude de sélection.

Ici, avec 4 variables et au plus 5 retards, la sélection compare un grand nombre de modèles sur seulement 55 observations. Le modèle final a 13 paramètres pour environ 52 observations utiles : peu de degrés de liberté.

## 4. Tests de stationnarité

* **ADF** : H0 = racine unitaire. Ne pas rejeter H0 ne prouve pas la non stationnarité (faible puissance).
* **KPSS** : H0 = stationnarité (autour d'un niveau ou d'une tendance). Pour des séries tendancielles comme LRM et LRY, la version « niveau » n'est pas adaptée, la version « tendance » l'est davantage.
* Les p-values de `tseries` sont tronquées (KPSS entre 0,01 et 0,10) : 0,01 ou 0,10 sont des bornes.

Règle de décision du dépôt : une série est dite stationnaire si l'ADF rejette et que le KPSS ne rejette pas ; non stationnaire dans le cas inverse ; sinon le résultat est classé « non concluant ». Les tests sont appliqués aux niveaux et aux différences premières, car exclure l'ordre I(2) exige de tester les différences. Le script d'origine ne testait que les niveaux.

## 4 bis. Condition d'application

L'approche aux bornes suppose qu'aucune variable n'est I(2) et que la variable dépendante est I(1) pour que le test de cointégration ait un sens. Des variables I(0) et I(1) peuvent être mélangées.

## 5. Test aux bornes (Pesaran, Shin et Smith, 2001)

On réécrit le modèle sous forme de correction d'erreur :

Δy_t = c + θ y_{t-1} + γ' x_{t-1} + Σ ψ_i Δy_{t-i} + Σ δ_{j,m} Δx_{j,t-m} + ε_t

Le test F porte sur H0 : θ = 0 et γ = 0 (absence de relation de long terme). La statistique est comparée à deux bornes critiques : l'une si toutes les variables sont I(0), l'autre si elles sont toutes I(1). F au dessus de la borne haute : cointégration. F en dessous de la borne basse : pas de cointégration. Entre les deux : non concluant. Les « cas » 1 à 5 précisent le traitement de la constante et de la tendance ; le dépôt reporte les cas 2 (constante restreinte) et 3 (constante libre, sans tendance), comme le projet d'origine, sans justification du choix dans ce dernier. Le choix du cas doit être argumenté (présence d'une tendance dans LRM et LRY).

Les p-values fournies par le package sont des approximations (Kripfganz et Schneider, 2020). La décision doit s'appuyer sur les bornes critiques imprimées dans `outputs/tables/bounds_test_case*.txt`.

## 6. Modèle à correction d'erreur et long terme

Dans l'ECM, le coefficient du terme de correction d'erreur est φ = −(1 − Σλ_i). Il doit être négatif et significatif pour qu'il y ait retour vers l'équilibre. Le multiplicateur de long terme du régresseur j est (Σ_m β_{j,m}) / (1 − Σλ_i), avec un écart type obtenu par la méthode delta.

Un coefficient court terme de l'ECM est une transformation des coefficients de l'ARDL : par exemple, le coefficient de ΔIDE_{t-1} est l'opposé du coefficient de IDE_{t-2} quand l'ordre de IDE vaut 2. Il ne s'agit donc pas d'un second effet indépendant, et l'interpréter séparément comme une « substitution » demande de la prudence.

## 7. Tests de diagnostic

| Test | H0 | Remarque |
|---|---|---|
| Breusch-Godfrey | pas d'autocorrélation | ordre 1 (origine) et ordre 4 (trimestriel) |
| Breusch-Pagan | variance constante | |
| Jarque-Bera | normalité | peu fiable sur de petits échantillons, mais un rejet net doit être examiné |
| OLS-CUSUM | paramètres stables | absent de l'analyse d'origine |
| Racines du polynôme AR | modèle dynamiquement stable | module minimal > 1 attendu |

Ne pas rejeter H0 n'est pas une preuve que l'hypothèse est vraie. Un rejet de la normalité remet en cause la validité des lois t et F usuelles en petit échantillon : cela ne peut pas être écarté simplement par « la structure du modèle reste valide ».

## 8. Limites de l'étude

* Petit échantillon (55 observations, environ 52 utilisées) et modèle chargé (13 paramètres).
* Période ancienne et marquée par des changements institutionnels possibles : la stabilité des paramètres doit être vérifiée (CUSUM).
* Sélection des retards par AIC non prise en compte dans l'inférence.
* Résultats de stationnarité parfois contradictoires entre ADF et KPSS (cas de IDE), et ordre d'intégration de LRM non établi (la différence première est non concluante) : une intégration d'ordre 2 n'est pas exclue pour cette variable.
* Écarts entre AIC faibles : le modèle ARDL(3,1,3,3) n'est qu'à 0,91 point d'AIC du modèle retenu, et plusieurs modèles plus parcimonieux sont proches.
* Valeurs critiques du test aux bornes de type asymptotique (la sortie du paquet indique T = 1000), alors que l'échantillon compte 52 observations utiles.
* Un résidu isolé (vers la fin de 1984) explique en grande partie le rejet de la normalité ; l'effet de cette observation sur les estimations n'a pas été étudié.
* Pas d'évaluation hors échantillon : le découpage apprentissage/test du script d'origine n'a jamais été exploité.
* Une association statistique de long terme ne prouve pas une relation causale.

## 9. Vérification arithmétique sur les valeurs publiées

Sur les valeurs arrondies de la présentation (calcul manuel, pas une réestimation) :

* 1 − (0,3192 + 0,5326 − 0,2687) = 0,4169, cohérent avec le coefficient d'ajustement −0,41685.
* 2,6202 / 0,41685 ≈ 6,2857, cohérent avec la constante de long terme.
* Le coefficient de ΔLRM_{t-1} vaut −(0,5326 − 0,2687) = −0,2639 et celui de ΔLRM_{t-2} vaut +0,2687 : cohérents avec l'ARDL.

Constat après exécution : le coefficient −1,4079 de ΔIDE(t−1) est l'opposé de celui de IDE(t−2), ce qui correspond à un ordre 2 pour IDE. Par ailleurs, 0,9965 × 0,41685 = 0,4154 diffère de 0,6728 : un retard de LRY l'explique, et l'estimation donne bien L(LRY,1) = −0,2574. Ces éléments sont ceux de l'ARDL(3,1,3,2), pas de l'ordre (3,0,3,3) du script initial.
