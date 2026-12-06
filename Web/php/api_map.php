<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

// On importe la connexion à la BDD
require_once 'config_db.php';

$action = $_GET['action'] ?? '';

try {
    if ($action === 'stations') {
        $stmt = $db->query("
            SELECT s.id_station_itinerance, s.nom_station, s.implantation_station, s.adresse_station, s.latitude, s.longitude, s.nbre_pdc, d.nom_departement
            FROM Station s
            JOIN Departement d ON s.code_departement = d.code_departement
        ");
        echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));

    } elseif ($action === 'pdcs_station') {
        $id_station = $_GET['id_station'] ?? '';
        if (!$id_station) {
            echo json_encode(['erreur' => 'id_station manquant']);
            exit;
        }
        $stmt = $db->prepare("
            SELECT p.id_pdc_itinerance, p.puissance_nominale, p.reservation, p.accessibilite_pmr, p.implantation_station, p.horaires, p.condition_acces, s.nom_station AS nom_enseigne
            FROM PDC p
            JOIN Station s ON p.id_station_itinerance = s.id_station_itinerance
            WHERE p.id_station_itinerance = :id_station
        ");
        $stmt->execute(['id_station' => $id_station]);
        echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));

    } elseif ($action === 'departements') {
        $stmt = $db->query("SELECT code_departement, nom_departement FROM Departement ORDER BY code_departement");
        echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));

    } else {
        echo json_encode(['erreur' => 'Action inconnue pour la carte']);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["erreur" => "Erreur API Map : " . $e->getMessage()]);
}
?>