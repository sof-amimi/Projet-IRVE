<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

require_once 'config_db.php';

$action = $_GET['action'] ?? '';

try {
    if ($action === 'predict_ia') {
        $id_pdc = $_GET['id_pdc'] ?? '';
        $target = $_GET['target'] ?? '';

        // 1. Récupération des données
        $stmt = $db->prepare("
            SELECT p.*, s.nom_station, s.nbre_pdc 
            FROM PDC p 
            JOIN Station s ON p.id_station_itinerance = s.id_station_itinerance 
            WHERE p.id_pdc_itinerance = :id
        ");
        $stmt->execute(['id' => $id_pdc]);
        $pdc_data = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$pdc_data) {
            echo json_encode(['erreur' => 'PDC introuvable']);
            exit;
        }

        // --- CORRECTION DES CHEMINS ---
        // On définit le chemin absolu vers ton dossier "py"
        $chemin_dossier_py = __DIR__ . '/../py/';
        $chemin_script_python = $chemin_dossier_py . 'predict.py';

        // On force la création du JSON temporaire DANS le dossier "py"
        $temp_file = $chemin_dossier_py . 'temp_pdc_' . time() . '.json';
        file_put_contents($temp_file, json_encode($pdc_data));

        // 2. Lancement de la commande Python avec les chemins absolus
        $commande = escapeshellcmd("python " . escapeshellarg($chemin_script_python) . " " . escapeshellarg($temp_file) . " " . escapeshellarg($target));
        $resultat_python = shell_exec($commande);

        // 3. Nettoyage du fichier temporaire
        if (file_exists($temp_file)) {
            unlink($temp_file);
        }
        
        // 4. Analyse du résultat
        $reponse = json_decode($resultat_python, true);
        if (!$reponse) {
             echo json_encode([
                 'erreur' => "Erreur script Python. Assure-toi que Python est bien installé et accessible.", 
                 'brut' => $resultat_python,
                 'commande_testee' => $commande // Très utile pour déboguer si ça bloque encore !
             ]);
             exit;
        }

        $reponse['donnees_borne'] = $pdc_data; 
        echo json_encode($reponse);
    } else {
        echo json_encode(['erreur' => 'Action inconnue pour la prédiction']);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["erreur" => "Erreur API IA : " . $e->getMessage()]);
}
?>