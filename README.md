# ⚡ Analyse et Prédiction des Infrastructures de Recharge (IRVE)

Projet complet de **Big Data, Machine Learning et Développement Web** réalisé dans le cadre du cycle ingénieur à l'ISEN Nantes. L'objectif est d'exploiter les données publiques françaises des bornes de recharge pour véhicules électriques (data.gouv.fr) afin d'analyser le déploiement territorial et de prédire les caractéristiques des stations.

---

## 🎯 Objectifs du projet

1. **Traitement & Nettoyage (Big Data) :** Fiabilisation d'une base brute de **182 000 points de charge** (52 variables) pour en extraire un jeu de données qualitatif.
2. **Analyse Statistique & Cartographie :** Exploration des corrélations (puissance, tarification, implantation) et visualisation de la densité territoriale.
3. **Modélisation Prédictive (IA) :** Prédiction des catégories de tarifs, du type d'implantation et des paliers de puissance nominale.
4. **Application Web Full-Stack :** Intégration des visualisations et des modèles dans une interface web interactive connectée à une base SQL.

---

## 🛠️ Stack Technique

* **Langages :** Python, R, SQL, HTML5 / CSS3, JavaScript
* **Data Science & ML :** Scikit-Learn, Pandas, NumPy, GridSearchCV, SMOTE
* **Visualisation & Cartographie :** Plotly, Folium, Matplotlib / Seaborn
* **Base de données & Outils :** PostgreSQL, Git / GitHub

---

## 📊 Méthodologie & Résultats Clés

### 1. Nettoyage et Préparation des Données
* Standardisation des variables booléennes et suppression des doublons sur la clé unique `id_pdc_itinerance`.
* Extraction et normalisation des tarifs en `€/kWh` via expressions régulières (**Regex**), réparation d'encodages corrompus et harmonisation HT/TTC.
* Filtrage des valeurs aberrantes sur la puissance nominale (`> 0 kW` jusqu'au 99e percentile).

### 2. Analyses Statistiques & Clustering Spatial
* **Tests d'hypothèses :** Corrélation de Spearman entre puissance et tarif ($r = 0.327, p < 2.2 \times 10^{-16}$), ANOVA sur le nombre de points de charge par implantation ($F = 746.4$), et test du Chi-deux sur les politiques tarifaires.
* **Segmentation géographique (K-Means) :** Découpage optimal du territoire français en **5 clusters spatiaux** (validé par un score de Silhouette de `0.51`).

### 3. Modèles de Machine Learning
* **Prédiction de la catégorie de tarif (Régression Logistique) :** Découpage par quantiles atteignant une **Accuracy de 95,4 %** (Kappa = `0.93`).
* **Prédiction du type d'implantation (Random Forest) :** Sélection des 10 meilleures variables par **Information Mutuelle**, permettant de passer d'un F1-score de `0.42` à **`0.90`** (le rééquilibrage SMOTE ayant été écarté après comparaison des matrices de confusion).
* **Prédiction de la puissance nominale (Classification par macro-classes) :** Pivot d'une régression continue (inadaptée aux paliers industriels) vers une classification en **4 macro-classes d'usage** (*Lente, Accélérée, Rapide, Ultra-Rapide*), atteignant **87,3 % d'Accuracy** (F1-macro = `0.83`).

---

## 📁 Structure du dépôt

```text
├── data/               # Échantillons de données nettoyées (format CSV)
├── notebooks/          # Notebooks d'exploration, statistiques et entraînement ML
├── src/                # Scripts Python de prétraitement et modèles sauvegardés
├── web/                # Code source de l'application web (Front-end & Back-end)
├── docs/               # Rapports détaillés Big Data et Intelligence Artificielle (PDF)
└── requirements.txt    # Dépendances Python du projet
