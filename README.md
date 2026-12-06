# ⚡ Analyse et Prédiction des Infrastructures de Recharge (IRVE)

Projet complet de **Big Data, Machine Learning et Développement Web** réalisé dans le cadre du cycle ingénieur à l'ISEN Nantes. Ce dépôt réunit les trois briques d'une chaîne de traitement de données complète, depuis le nettoyage des données brutes sous R jusqu'à leur exploitation dans une application web interactive.

---

## 🔄 Architecture et Flux du Projet (Pipeline)

Le projet s'articule en **trois étapes séquentielles** :

1. **Étape 1 — Big Data & Statistiques (`1_BigData_R/`) :**
   * Importation de la base brute nationale des bornes de recharge (182 000 lignes, 52 variables) sous **RStudio**.
   * Nettoyage, normalisation des tarifs par Regex, gestion des valeurs aberrantes et analyses statistiques (Spearman, ANOVA, Chi-deux).
   * **Livrable :** Exportation du jeu de données propre et fiabilisé (`export_IA.csv`).

2. **Étape 2 — Intelligence Artificielle (`2_MachineLearning_Python/`) :**
   * Exploitation du fichier `export_IA.csv` en **Python** pour répondre à 4 besoins clients distincts : cartographie interactive, clustering géographique (K-Means) et modèles de classification prédictive (Random Forest).
   * **Livrable :** Entraînement et exportation des modèles sérialisés (`.pkl`) et des préprocesseurs associés.

3. **Étape 3 — Application Web Full-Stack (`3_Application_Web/`) :**
   * Intégration des données nettoyées dans une base relationnelle SQL (`import_mcd.php`).
   * Création d'une interface web interactive permettant de visualiser les statistiques et de lancer des prédictions en direct via des API **PHP** appelant les modèles **Python** générés à l'étape 2.

---

## 🛠️ Stack Technique

* **Big Data & Statistiques :** R, RStudio (tidyverse, ggplot2, leaflet)
* **Machine Learning & Data Science :** Python, Scikit-Learn, Pandas, NumPy, Plotly, Folium
* **Web & Base de données :** PHP, HTML5 / CSS3, JavaScript, SQL (PostgreSQL / MySQL)
* **Outils :** Git / GitHub

---

## 📊 Résultats Clés des Modèles

* **Clustering Spatial (Besoin 2) :** Segmentation du territoire français en **5 clusters géographiques** via K-Means (score de Silhouette de `0.51`).
* **Prédiction du Type d'Implantation (Besoin 3) :** Sélection des 10 meilleures variables par **Information Mutuelle** couplée à un **Random Forest**, atteignant un **F1-score de `0.90`**.
* **Prédiction de la Puissance Nominale (Besoin 4) :** Regroupement des 13 paliers industriels en **4 macro-classes d'usage** (*Lente, Accélérée, Rapide, Ultra-Rapide*), permettant d'atteindre **87,3 % d'Accuracy** (F1-macro = `0.83`).

---

## 📁 Structure du dépôt

```text
├── 1_BigData_R/                  # Scripts RStudio : nettoyage, statistiques et génération de export_IA.csv
├── 2_MachineLearning_Python/     # Notebooks et scripts Python générant les modèles (.pkl) par besoin client
├── 3_Application_Web/            # Site web complet (Front-end, API PHP, scripts d'inférence Python et MCD)
├── docs/                         # Rapports détaillés (Big Data & IA), slides de présentation et maquettes
├── .gitignore                    # Exclusion des fichiers volumineux (.csv bruts et modèles .pkl)
└── README.md
