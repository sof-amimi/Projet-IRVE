import sys
import json
import pandas as pd
from sklearn.cluster import KMeans
import os

def predict_clusters():
    try:
        # 1. Lire le fichier JSON temporaire envoyé par PHP (sys.argv[1])
        fichier_json = sys.argv[1]

        with open(fichier_json, 'r', encoding='utf-8') as f:
            data = json.load(f)

        # 2. Transformer en DataFrame Pandas
        df = pd.DataFrame(data)

        # 3. Nettoyage et conversion des coordonnées
        # On force la conversion en nombres pour éviter les bugs si la BDD renvoie du texte
        df['latitude'] = pd.to_numeric(df['latitude'], errors='coerce')
        df['longitude'] = pd.to_numeric(df['longitude'], errors='coerce')
        df_geo = df.dropna(subset=['latitude', 'longitude'])

        # Filtrage pour la France (pour ignorer les points aberrants au milieu de l'océan)
        lat_min, lat_max = 41.0, 51.5
        lon_min, lon_max = -5.5, 10.0
        df_france = df_geo[
            (df_geo['latitude'] >= lat_min) &
            (df_geo['latitude'] <= lat_max) &
            (df_geo['longitude'] >= lon_min) &
            (df_geo['longitude'] <= lon_max)
        ].copy()

        if df_france.empty:
            print(json.dumps({"erreur": "Aucune donnée de localisation valide trouvée en France."}))
            return

        X_spatial = df_france[['latitude', 'longitude']]

        # 4. Application du modèle K-Means
        kmeans = KMeans(n_clusters=5, random_state=42, n_init='auto')
        df_france['cluster'] = kmeans.fit_predict(X_spatial)
        
        # On s'assure que le cluster est bien un entier Python classique pour le JSON
        df_france['cluster'] = df_france['cluster'].astype(int)

        # 5. Échantillonnage : on tire 5000 points au hasard
        # C'est pour éviter que ton navigateur freeze en affichant la carte
        n_echantillon = min(5000, len(df_france))
        df_echantillon = df_france.sample(n=n_echantillon, random_state=42)

        # 6. Préparation des données finales
        df_out = df_echantillon[['nom_station', 'latitude', 'longitude', 'cluster', 'puissance_nominale']].copy()
        df_out = df_out.fillna('Inconnu')

        # Transformation en dictionnaire classique
        records = df_out.to_dict(orient='records')

        # 7. Renvoyer le résultat en JSON à PHP
        print(json.dumps(records))

    except Exception as e:
        # En cas de crash, on renvoie l'erreur pour la voir dans la console ou l'alert JS
        print(json.dumps({"erreur": str(e)}))

if __name__ == "__main__":
    predict_clusters()