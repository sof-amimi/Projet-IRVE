# Besoin 3 — Classification du Type d'Implantation des Bornes

## Description

Ce script charge un modèle de **classification supervisée** pré-entraîné pour prédire le **type d'implantation** d'une borne de recharge (`implantation_station`) à partir de ses caractéristiques techniques. Il effectue un test à l'aveugle sur 10 bornes tirées aléatoirement et affiche les résultats.

## Fonctionnement

1. Chargement du préprocesseur (`preprocesseur_b3.pkl`) et du modèle (`modele_classification_b3.pkl`)
2. Chargement du fichier de données `export_IA.csv`
3. Tirage aléatoire de 10 bornes
4. Transformation des données via le préprocesseur
5. Prédiction par le modèle IA
6. Comparaison entre la prédiction et la valeur réelle, avec affichage du score

## Prérequis

### Fichiers nécessaires
| Fichier | Description |
|---|---|
| `export_IA.csv` | Jeu de données des bornes de recharge |
| `preprocesseur_b3.pkl` | Préprocesseur sérialisé (encodage + normalisation) |
| `modele_classification_b3.pkl` | Modèle de classification sérialisé |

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
python Besoin3_Script_Final.py
```

## Exemple de sortie

```
===========================================================================
 TEST À L'AVEUGLE SUR 10 BORNES ALÉATOIRES
===========================================================================
Borne 1 : Station Example
   L'IA a deviné    : Voirie
   Réalité terrain  : Voirie
   Résultat         : SUCCÈS
---------------------------------------------------------------------------
...
SCORE FINAL DE L'IA SUR CE TIRAGE : 8 / 10
```

## Colonnes utilisées

### Variables numériques
| Colonne | Description |
|---|---|
| `nbre_pdc` | Nombre de points de charge |
| `puissance_nominale` | Puissance en kW |
| `tarification` | Type de tarification |

### Variables catégorielles
| Colonne | Description |
|---|---|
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
| `implantation_station` | Type d'implantation de la borne (à prédire) |
