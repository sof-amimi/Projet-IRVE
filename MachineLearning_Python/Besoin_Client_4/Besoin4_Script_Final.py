import pandas as pd
import joblib

# Convertit la puissance numérique réelle en macro-classe pour pouvoir comparer
def assigner_categorie(puissance):
    if puissance < 11:
        return '1_Lente (<11kW)'
    elif puissance <= 43:
        return '2_Accelere (22-43kW)'
    elif puissance <= 120:
        return '3_Rapide (50-120kW)'
    else:
        return '4_Ultra_Rapide (>=150kW)'

def tester_classification_puissance():
    print("Chargement des données et de l'IA (Besoin 4 - Classification) en cours...\n")
    try:
        # 1. Chargement des modèles
        preprocesseur = joblib.load('preprocesseur_b4.pkl')
        modele = joblib.load('modele_classification_b4.pkl')
        
        # 2. Chargement des données
        df = pd.read_csv('export_IA.csv', low_memory=False)
        
        # 3. Préparation et nettoyage initial
        df_b4 = df.dropna(subset=['implantation_station', 'puissance_nominale']).copy()
        
        # 4. Tirage au sort de 10 lignes
        echantillon = df_b4.sample(n=10)
        
        # Colonnes utilisées par le modèle
        features_num = ['nbre_pdc', 'tarification']
        features_cat = [
            'implantation_station', 'restriction_gabarit', 'horaires',
            'cable_t2_attache', 'raccordement', 'prise_type_ef',
            'prise_type_2', 'reservation'
        ]
        
        # 5. Séparation et formatage
        X_sample = echantillon[features_num + features_cat].copy()
        X_sample[features_num] = X_sample[features_num].fillna(0)
        X_sample[features_cat] = X_sample[features_cat].fillna("Inconnu").astype(str)
        
        # 6. Transformation et prédictions
        X_sample_processed = preprocesseur.transform(X_sample)
        predictions = modele.predict(X_sample_processed)
        
        # 7. Affichage et évaluation visuelle
        score = 0
        for i, (index, row) in enumerate(echantillon.iterrows()):
            vraie_valeur_num = row['puissance_nominale']
            vraie_categorie = assigner_categorie(vraie_valeur_num)
            prediction_ia = predictions[i]
            
            if vraie_categorie == prediction_ia:
                statut = "SUCCÈS"
                score += 1
            else:
                statut = "ERREUR"
                
            nom_station = str(row.get('nom_station', 'Station Anonyme'))
            if nom_station == "nan": 
                nom_station = 'Station Anonyme'
                
            print(f"Borne {i+1} : {nom_station[:50]}")
            print(f"   Puissance réelle : {vraie_valeur_num} kW -> {vraie_categorie}")
            print(f"   L'IA a prédit    : {prediction_ia}")
            print(f"   Résultat         : {statut}")
            print("-" * 75)
            
        print(f"\nSCORE FINAL DE L'IA SUR CE TIRAGE : {score} / 10")
        print("="*75)
            
    except FileNotFoundError:
        print("Erreur : Fichier introuvable. Assure-toi que preprocesseur_b4.pkl, modele_classification_b4.pkl et export_IA.csv sont présents.")

if __name__ == "__main__":
    tester_classification_puissance()