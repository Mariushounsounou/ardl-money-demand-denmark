# Données

L'analyse utilise le jeu de données `denmark` fourni avec le paquet R **ARDL**. Aucun fichier de données n'est stocké dans ce dépôt.

```r
data("denmark", package = "ARDL")
```

Contenu : quatre variables (LRM, LRY, IBO, IDE), fréquence trimestrielle, de 1974T1 à 1987T3, soit 55 observations.

Le paquet **urca** contient aussi un jeu nommé `denmark`, avec une variable supplémentaire. Les scripts chargent explicitement la version du paquet ARDL et choisissent les colonnes par nom.

Les définitions précises des variables et la source d'origine sont dans la documentation du paquet (`?ARDL::denmark`).
