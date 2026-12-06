import pandas as pd
from sklearn.cluster import KMeans

def tester_clustering_visuellement():
    print("Chargement des données géographiques et de l'algorithme en cours...\n")
    try:
        # Chargement du fichier CSV
        df = pd.read_csv('export_IA.csv', low_memory=False)
        
        # Nettoyage : on garde uniquement les lignes avec des coordonnées
        df_geo = df.dropna(subset=['consolidated_latitude', 'consolidated_longitude'])
        
        # Filtrage pour la France (comme dans le notebook)
        lat_min, lat_max = 41.0, 51.5
        lon_min, lon_max = -5.5, 10.0
        df_france = df_geo[
            (df_geo['consolidated_latitude'] >= lat_min) &
            (df_geo['consolidated_latitude'] <= lat_max) &
            (df_geo['consolidated_longitude'] >= lon_min) &
            (df_geo['consolidated_longitude'] <= lon_max)
        ].copy()
        
        X_spatial = df_france[['consolidated_latitude', 'consolidated_longitude']]
        
        # Application du modèle K-Means avec 5 clusters
        kmeans = KMeans(n_clusters=5, random_state=42, n_init='auto')
        df_france['cluster'] = kmeans.fit_predict(X_spatial)
        
        # Tirage au sort de 10 lignes
        echantillon = df_france.sample(n=10)
        
        for i, (index, row) in enumerate(echantillon.iterrows()):
            nom_station = str(row.get('nom_station', 'Station Anonyme'))
            if nom_station == "nan": 
                nom_station = 'Station Anonyme'
                
            print(f"Borne {i+1} : {nom_station[:50]}")
            print(f"   Latitude   : {row['consolidated_latitude']}")
            print(f"   Longitude  : {row['consolidated_longitude']}")
            print(f"   => Assignée au CLUSTER {row['cluster']}")
            print("-" * 75)
            
        print("\nNote : Chaque cluster représente une zone géographique spécifique découverte par l'IA.")
        print("="*75)
            
    except FileNotFoundError:
        print("Erreur : Fichier 'export_IA.csv' introuvable.")

if __name__ == "__main__":
    tester_clustering_visuellement()