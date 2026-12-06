<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

// On inclut la connexion à la BDD (même niveau de dossier)
require_once 'config_db.php';

try {
    // 1. Récupération des données géographiques depuis la BDD MySQL
    // On prend le nom, lat, lon, et la puissance max de la station
    $stmt = $db->prepare("
        SELECT s.nom_station, s.latitude, s.longitude, MAX(p.puissance_nominale) as puissance_nominale
        FROM Station s
        LEFT JOIN PDC p ON s.id_station_itinerance = p.id_station_itinerance
        WHERE s.latitude IS NOT NULL AND s.longitude IS NOT NULL
        GROUP BY s.id_station_itinerance
    ");
    $stmt->execute();
    $stations_data = $stmt->fetchAll(PDO::FETCH_ASSOC);

    if (!$stations_data) {
        echo json_encode(['erreur' => 'Aucune station trouvée dans la base de données.']);
        exit;
    }

    // 2. Création du fichier temporaire DANS le dossier "py"
    $chemin_dossier_py = __DIR__ . '/../py/';
    $chemin_script_python = $chemin_dossier_py . 'predict_clusters.py';
    $temp_file = $chemin_dossier_py . 'temp_stations_' . time() . '.json';

    file_put_contents($temp_file, json_encode($stations_data));

    // 3. Lancement de la commande Python
    $commande = escapeshellcmd("python " . escapeshellarg($chemin_script_python) . " " . escapeshellarg($temp_file));
    $resultat_python = shell_exec($commande);

    // 4. Nettoyage du fichier temporaire
    if (file_exists($temp_file)) {
        unlink($temp_file);
    }

    // 5. Renvoi du résultat au JavaScript
    if (!$resultat_python) {
        echo json_encode(['erreur' => "Erreur : Le script Python n'a rien renvoyé. Vérifie que Python est bien installé et que le script n'a pas d'erreur de syntaxe."]);
        exit;
    }

    echo $resultat_python;

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["erreur" => "Erreur BDD/API Clusters : " . $e->getMessage()]);
}
?>