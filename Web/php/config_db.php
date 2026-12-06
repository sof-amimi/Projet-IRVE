<?php
define('DB_SERVER', 'localhost');
define('DB_NAME', 'samimi28');
define('DB_USER', 'samimi28');
define('DB_PASSWORD', '8nsKigDew-i7oUbZ');

try {
    $dsn = 'mysql:host=' . DB_SERVER . ';dbname=' . DB_NAME . ';charset=utf8mb4';
    $db = new PDO($dsn, DB_USER, DB_PASSWORD);
    $db->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch (PDOException $e) {
    header('Content-Type: application/json; charset=utf-8');
    http_response_code(500);
    echo json_encode(["erreur" => "Erreur de connexion MySQL : " . $e->getMessage()]);
    exit;
}
?>