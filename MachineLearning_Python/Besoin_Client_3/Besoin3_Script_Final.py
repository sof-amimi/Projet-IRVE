import pandas as pd
import joblib

def tester_model_visuellement():
    print("Chargement des données et de l'IA en cours...\n")
    try:
        # 1. Chargement des modèles (le traducteur et l'algorithme)
        preprocesseur = joblib.load('preprocesseur_b3.pkl')
        modele = joblib.load('modele_classification_b3.pkl')
        
        # 2. Chargement du fichier CSV d'origine
        # (low_memory=False évite les petits avertissements de Pandas sur les gros fichiers)
        df = pd.read_csv('export_IA.csv', low_memory=False)
        
        # On supprime par sécurité les lignes qui n'ont pas de cible renseignée
        df_propre = df.dropna(subset=['implantation_station'])
        
        # 3. Tirage au sort de 10 lignes !
        echantillon = df_propre.sample(n=10)
        
        # On rappelle les variables que ton modèle connait
        features_num = ['nbre_pdc', 'puissance_nominale', 'tarification']
        features_cat = [
            'restriction_gabarit', 'horaires', 'cable_t2_attache', 
            'raccordement', 'prise_type_ef', 'prise_type_2', 'reservation'
        ]
        
        # 4. Séparation des données pour le test
        X_sample = echantillon[features_num + features_cat].copy()
        
        # Petit nettoyage de sécurité (le même que pour l'entraînement)
        for col in features_num:
            X_sample[col] = pd.to_numeric(X_sample[col], errors='coerce').fillna(0)
        for col in features_cat:
            X_sample[col] = X_sample[col].fillna("Inconnu").astype(str)
            
        # 5. La magie opère : Transformation puis Prédiction de l'IA
        X_processed = preprocesseur.transform(X_sample)
        predictions = modele.predict(X_processed)
        
        # 6. Affichage très visuel pour la soutenance
        print("="*75)
        print(" TEST À L'AVEUGLE SUR 10 BORNES ALÉATOIRES ")
        print("="*75)
        
        score = 0
        # On fait une boucle pour afficher chaque borne une par une
        for i, (index, row) in enumerate(echantillon.iterrows()):
            vraie_valeur = row['implantation_station']
            prediction_ia = predictions[i]
            
            # Gestion des icônes de succès/échec
            if vraie_valeur == prediction_ia:
                statut = "SUCCÈS"
                score += 1
            else:
                statut = "ERREUR"
                
            # On récupère le nom de la station ou la ville pour donner du contexte métier
            nom_station = str(row.get('nom_station', 'Station Anonyme'))
            if nom_station == "nan": 
                nom_station = 'Station Anonyme'
                
            # Affichage formaté (le [:50] coupe le nom s'il est trop long)
            print(f"Borne {i+1} : {nom_station[:50]}")
            print(f"   L'IA a deviné    : {prediction_ia}")
            print(f"   Réalité terrain  : {vraie_valeur}")
            print(f"   Résultat         : {statut}")
            print("-" * 75)
            
        print(f"\nSCORE FINAL DE L'IA SUR CE TIRAGE : {score} / 10")
        print("="*75)
        
    except FileNotFoundError as e:
        print(f"Erreur : Fichier introuvable. Assure-toi que les .pkl et le .csv sont dans le même dossier.")
        print(f"Détail de l'erreur : {e}")
    except Exception as e:
        print(f"Une erreur inattendue est survenue : {e}")

# Lancement du test
if __name__ == "__main__":
    tester_model_visuellement()