<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

require_once 'config_db.php';

$action = $_GET['action'] ?? '';
$dept   = $_GET['dept'] ?? '44';

try {
    if ($action === 'dashboard_stats') {
        $res = [];

        // 1. Top 10 Opérateurs
        $stmt = $db->prepare("SELECT nom_station AS label, COUNT(*) AS total FROM Station WHERE code_departement = :dept AND nom_station IS NOT NULL AND nom_station != '' GROUP BY nom_station ORDER BY total DESC LIMIT 10");
        $stmt->execute(['dept' => $dept]);
        $res['operateurs'] = $stmt->fetchAll(PDO::FETCH_ASSOC);

        // 2. Types d'implantations
        $stmt = $db->prepare("SELECT implantation_station AS label, COUNT(*) AS total FROM Station WHERE code_departement = :dept AND implantation_station IS NOT NULL AND implantation_station != '' GROUP BY implantation_station ORDER BY total DESC");
        $stmt->execute(['dept' => $dept]);
        $res['implantations'] = $stmt->fetchAll(PDO::FETCH_ASSOC);

        // 3. Répartition des puissances
        $stmt = $db->prepare("SELECT p.puissance_nominale AS label, COUNT(*) AS total FROM PDC p JOIN Station s ON p.id_station_itinerance = s.id_station_itinerance WHERE s.code_departement = :dept AND p.puissance_nominale IS NOT NULL AND p.puissance_nominale > 0 GROUP BY p.puissance_nominale ORDER BY CAST(p.puissance_nominale AS DECIMAL) ASC");
        $stmt->execute(['dept' => $dept]);
        $res['puissances'] = $stmt->fetchAll(PDO::FETCH_ASSOC);

        // 4. Tarification
        $stmt = $db->prepare("SELECT p.tarification AS label, COUNT(*) AS total FROM PDC p JOIN Station s ON p.id_station_itinerance = s.id_station_itinerance WHERE s.code_departement = :dept AND p.tarification IS NOT NULL AND p.tarification != '' GROUP BY p.tarification ORDER BY total DESC LIMIT 6");
        $stmt->execute(['dept' => $dept]);
        $res['tarifications'] = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode($res);
    } else {
        echo json_encode(['erreur' => 'Action inconnue pour les stats']);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["erreur" => "Erreur API Stats : " . $e->getMessage()]);
}
?>