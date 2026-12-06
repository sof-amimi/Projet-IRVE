# Besoin 4 — Classification de la Puissance des Bornes de Recharge

## Description

Ce script utilise un modèle de **classification supervisée** pré-entraîné pour prédire la **catégorie de puissance** d'une borne de recharge à partir de ses caractéristiques. Il teste le modèle sur 10 bornes aléatoires et compare la catégorie prédite à la catégorie réelle calculée depuis la puissance nominale.

## Catégories de puissance

| Catégorie | Plage |
|---|---|
| `1_Lente` | < 11 kW |
| `2_Accelere` | 11 kW – 43 kW |
| `3_Rapide` | 43 kW – 120 kW |
| `4_Ultra_Rapide` | ≥ 150 kW |

## Fonctionnement

1. Chargement du préprocesseur (`preprocesseur_b4.pkl`) et du modèle (`modele_classification_b4.pkl`)
2. Chargement du fichier de données `export_IA.csv`
3. Tirage aléatoire de 10 bornes
4. Transformation des données via le préprocesseur
5. Prédiction de la catégorie de puissance par le modèle IA
6. Comparaison avec la catégorie réelle dérivée de `puissance_nominale`
7. Affichage du score final

## Prérequis

### Fichiers nécessaires
| Fichier | Description |
|---|---|
| `export_IA.csv` | Jeu de données des bornes de recharge |
| `preprocesseur_b4.pkl` | Préprocesseur sérialisé (encodage + normalisation) |
| `modele_classification_b4.pkl` | Modèle de classification sérialisé |

> ⚠️ Les trois fichiers doivent se trouver dans le **même dossier** que le script.

### Dépendances Python
```
pandas
scikit-learn
joblib
```

Installation :
```bash
pip install pandas scikit-learn joblib
```

## Utilisation

```bash
python Besoin4_Script_Final.py
```

## Exemple de sortie

```
Borne 1 : Station Example
   Puissance réelle : 22.0 kW -> 2_Accelere (22-43kW)
   L'IA a prédit    : 2_Accelere (22-43kW)
   Résultat         : SUCCÈS
---------------------------------------------------------------------------
...
SCORE FINAL DE L'IA SUR CE TIRAGE : 9 / 10
```

## Colonnes utilisées

### Variables numériques
| Colonne | Description |
|---|---|
| `nbre_pdc` | Nombre de points de charge |
| `tarification` | Type de tarification |

### Variables catégorielles
| Colonne | Description |
|---|---|
| `implantation_station` | Type d'implantation de la borne |
| `restriction_gabarit` | Restriction de gabarit |
| `horaires` | Plages horaires d'ouverture |
| `cable_t2_attache` | Présence d'un câble T2 attaché |
| `raccordement` | Type de raccordement |
| `prise_type_ef` | Présence d'une prise de type E/F |
| `prise_type_2` | Présence d'une prise de type 2 |
| `reservation` | Possibilité de réservation |

### Variable cible
| Colonne | Description |
|---|---|
| `puissance_nominale` | Puissance réelle en kW (convertie en catégorie pour évaluation) |
