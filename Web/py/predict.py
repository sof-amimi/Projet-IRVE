import sys
import json
import joblib
import pandas as pd
import os

def assigner_categorie(puissance):
    try:
        p = float(puissance)
        if p < 11: return '1_Lente (<11kW)'
        elif p <= 43: return '2_Accelere (22-43kW)'
        elif p <= 120: return '3_Rapide (50-120kW)'
        else: return '4_Ultra_Rapide (>=150kW)'
    except:
        return 'Inconnu'

try:
    # --- LA MAGIE EST ICI ---
    # Récupère le chemin exact du dossier contenant ce script (ton dossier 'py')
    BASE_DIR = os.path.dirname(os.path.abspath(__file__))

    # 1. Lire les paramètres envoyés par PHP
    fichier_json = sys.argv[1]
    target = sys.argv[2] 

    # 2. Charger les données de la borne
    # On précise qu'on gère l'encodage utf-8 pour éviter les bugs avec les accents (ex: "Accéléré")
    with open(fichier_json, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    df = pd.DataFrame([data])
    resultat = {}

    # 3. Prédiction
    if target == 'Implantation':
        # On dit à Python de chercher les pkl dans BASE_DIR (le dossier 'py')
        preprocesseur = joblib.load(os.path.join(BASE_DIR, 'preprocesseur_b3.pkl'))
        modele = joblib.load(os.path.join(BASE_DIR, 'modele_classification_b3.pkl'))
        
        features_num = ['nbre_pdc', 'puissance_nominale', 'tarification']
        features_cat = ['restriction_gabarit', 'horaires', 'cable_t2_attache', 'raccordement', 'prise_type_ef', 'prise_type_2', 'reservation']
        
        for col in features_num: df[col] = pd.to_numeric(df.get(col, 0), errors='coerce').fillna(0)
        for col in features_cat: df[col] = df.get(col, "Inconnu").fillna("Inconnu").astype(str)
        
        X = df[features_num + features_cat]
        pred = modele.predict(preprocesseur.transform(X))[0]
        
        resultat['prediction'] = str(pred)
        resultat['realite'] = str(data.get('implantation_station', 'Inconnu'))

    elif target == 'Puissance nominale':
        preprocesseur = joblib.load(os.path.join(BASE_DIR, 'preprocesseur_b4.pkl'))
        modele = joblib.load(os.path.join(BASE_DIR, 'modele_classification_b4.pkl'))
        
        features_num = ['nbre_pdc', 'tarification']
        features_cat = ['implantation_station', 'restriction_gabarit', 'horaires', 'cable_t2_attache', 'raccordement', 'prise_type_ef', 'prise_type_2', 'reservation']
        
        for col in features_num: df[col] = pd.to_numeric(df.get(col, 0), errors='coerce').fillna(0)
        for col in features_cat: df[col] = df.get(col, "Inconnu").fillna("Inconnu").astype(str)
        
        X = df[features_num + features_cat]
        pred = modele.predict(preprocesseur.transform(X))[0]
        
        resultat['prediction'] = str(pred)
        resultat['realite'] = assigner_categorie(data.get('puissance_nominale', 0))

    # 4. Renvoyer la réponse à PHP
    print(json.dumps(resultat))

except Exception as e:
    # On renvoie l'erreur exacte pour que PHP te l'affiche à l'écran, c'est super utile pour débugger !
    print(json.dumps({"erreur": str(e)}))