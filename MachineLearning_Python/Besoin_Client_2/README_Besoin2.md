# Besoin 2 — Clustering Géographique des Bornes de Recharge

## Description

Ce script applique un algorithme de **clustering K-Means** sur les coordonnées géographiques des bornes de recharge électrique en France. Il permet de regrouper automatiquement les bornes en zones géographiques distinctes, sans intervention humaine.

## Fonctionnement

1. Chargement du fichier de données `export_IA.csv`
2. Nettoyage des lignes sans coordonnées GPS
3. Filtrage pour ne conserver que les bornes situées en France métropolitaine
4. Application de l'algorithme **K-Means** avec **5 clusters**
5. Tirage aléatoire de 10 bornes et affichage de leur cluster assigné

## Prérequis

### Fichiers nécessaires
| Fichier | Description |
|---|---|
| `export_IA.csv` | Jeu de données des bornes de recharge |

### Dépendances Python
```
pandas
scikit-learn
```

Installation :
```bash
pip install pandas scikit-learn
```

## Utilisation

```bash
python Besoin2_Script_Final.py
```

## Exemple de sortie

```
Borne 1 : Station Example
   Latitude   : 48.8566
   Longitude  : 2.3522
   => Assignée au CLUSTER 2
---------------------------------------------------------------------------
...
Note : Chaque cluster représente une zone géographique spécifique découverte par l'IA.
```

## Colonnes utilisées

| Colonne | Rôle |
|---|---|
| `consolidated_latitude` | Coordonnée latitude de la borne |
| `consolidated_longitude` | Coordonnée longitude de la borne |
| `nom_station` | Nom de la station (affiché pour contexte) |

## Paramètres du modèle

| Paramètre | Valeur |
|---|---|
| Nombre de clusters | 5 |
| Random state | 42 |
| Algorithme | K-Means |
