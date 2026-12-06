<?php
// On laisse le temps au serveur de tout traiter
ini_set('max_execution_time', 0);
ini_set('memory_limit', '-1');

define('DB_SERVER', 'localhost');
define('DB_NAME', 'samimi28');
define('DB_USER', 'samimi28'); 
define('DB_PASSWORD', '8nsKigDew-i7oUbZ');

$fichier_csv = 'export_IA.csv';
$separateur = ',';

try {
    $db = new PDO("mysql:host=".DB_SERVER.";dbname=".DB_NAME.";charset=utf8mb4", DB_USER, DB_PASSWORD);
    $db->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    echo "<h3>1. Nettoyage et création des 3 tables...</h3>";
    
    // On désactive la vérification des clés étrangères le temps de la création
    $db->exec("SET FOREIGN_KEY_CHECKS = 0;");
    $db->exec("DROP TABLE IF EXISTS PDC, Station, Departement;");
    
    // Table DEPARTEMENT
    $db->exec("CREATE TABLE Departement (
        code_departement VARCHAR(3) PRIMARY KEY,
        nom_departement VARCHAR(100)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");

    // Table STATION
    $db->exec("CREATE TABLE Station (
        id_station_itinerance VARCHAR(100) PRIMARY KEY,
        code_departement VARCHAR(3),
        nom_station VARCHAR(255),
        implantation_station VARCHAR(255),
        nbre_pdc INT,
        adresse_station VARCHAR(255),
        latitude DECIMAL(10,8),
        longitude DECIMAL(11,8),
        INDEX (code_departement)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");

    // Table PDC
    // Note: J'ai corrigé tes petites fautes de frappe (of -> ef, cos -> ccs) pour que ça matche le CSV
    $db->exec("CREATE TABLE PDC (
        id_pdc_itinerance VARCHAR(100) PRIMARY KEY,
        id_station_itinerance VARCHAR(100),
        tarification VARCHAR(255),
        puissance_nominale DECIMAL(10,2),
        reservation VARCHAR(50),
        accessibilite_pmr VARCHAR(50),
        raccordement VARCHAR(50),
        restriction_gabarit VARCHAR(255),
        implantation_station VARCHAR(255),
        horaires VARCHAR(255),
        cable_t2_attache VARCHAR(50),
        prise_type_ef VARCHAR(10),
        prise_type_2 VARCHAR(10),
        prise_type_combo_ccs VARCHAR(10),
        prise_type_autre VARCHAR(10),
        prise_type_chademo VARCHAR(10),
        condition_acces VARCHAR(255),
        INDEX (id_station_itinerance)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;");

    echo "<h3>2. Insertion de la liste des départements...</h3>";
    // Liste des départements (incluant DOM-TOM et Corse)
    $liste_dept = [
        '01'=>'Ain', '02'=>'Aisne', '03'=>'Allier', '04'=>'Alpes-de-Haute-Provence', '05'=>'Hautes-Alpes', '06'=>'Alpes-Maritimes', '07'=>'Ardèche', '08'=>'Ardennes', '09'=>'Ariège', '10'=>'Aube', '11'=>'Aude', '12'=>'Aveyron', '13'=>'Bouches-du-Rhône', '14'=>'Calvados', '15'=>'Cantal', '16'=>'Charente', '17'=>'Charente-Maritime', '18'=>'Cher', '19'=>'Corrèze', '2A'=>'Corse-du-Sud', '2B'=>'Haute-Corse', '21'=>'Côte-d\'Or', '22'=>'Côtes-d\'Armor', '23'=>'Creuse', '24'=>'Dordogne', '25'=>'Doubs', '26'=>'Drôme', '27'=>'Eure', '28'=>'Eure-et-Loir', '29'=>'Finistère', '30'=>'Gard', '31'=>'Haute-Garonne', '32'=>'Gers', '33'=>'Gironde', '34'=>'Hérault', '35'=>'Ille-et-Vilaine', '36'=>'Indre', '37'=>'Indre-et-Loire', '38'=>'Isère', '39'=>'Jura', '40'=>'Landes', '41'=>'Loir-et-Cher', '42'=>'Loire', '43'=>'Haute-Loire', '44'=>'Loire-Atlantique', '45'=>'Loiret', '46'=>'Lot', '47'=>'Lot-et-Garonne', '48'=>'Lozère', '49'=>'Maine-et-Loire', '50'=>'Manche', '51'=>'Marne', '52'=>'Haute-Marne', '53'=>'Mayenne', '54'=>'Meurthe-et-Moselle', '55'=>'Meuse', '56'=>'Morbihan', '57'=>'Moselle', '58'=>'Nièvre', '59'=>'Nord', '60'=>'Oise', '61'=>'Orne', '62'=>'Pas-de-Calais', '63'=>'Puy-de-Dôme', '64'=>'Pyrénées-Atlantiques', '65'=>'Hautes-Pyrénées', '66'=>'Pyrénées-Orientales', '67'=>'Bas-Rhin', '68'=>'Haut-Rhin', '69'=>'Rhône', '70'=>'Haute-Saône', '71'=>'Saône-et-Loire', '72'=>'Sarthe', '73'=>'Savoie', '74'=>'Haute-Savoie', '75'=>'Paris', '76'=>'Seine-Maritime', '77'=>'Seine-et-Marne', '78'=>'Yvelines', '79'=>'Deux-Sèvres', '80'=>'Somme', '81'=>'Tarn', '82'=>'Tarn-et-Garonne', '83'=>'Var', '84'=>'Vaucluse', '85'=>'Vendée', '86'=>'Vienne', '87'=>'Haute-Vienne', '88'=>'Vosges', '89'=>'Yonne', '90'=>'Territoire de Belfort', '91'=>'Essonne', '92'=>'Hauts-de-Seine', '93'=>'Seine-Saint-Denis', '94'=>'Val-de-Marne', '95'=>'Val-d\'Oise', '971'=>'Guadeloupe', '972'=>'Martinique', '973'=>'Guyane', '974'=>'La Réunion', '976'=>'Mayotte', 'NC'=>'Non Connu'
    ];
    
    $stmt_dept = $db->prepare("INSERT INTO Departement (code_departement, nom_departement) VALUES (?, ?)");
    foreach ($liste_dept as $code => $nom) {
        $stmt_dept->execute([$code, $nom]);
    }

    echo "<h3>3. Lecture du CSV et répartition dans Station et PDC...</h3>";
    $file = fopen($fichier_csv, 'r');
    $headers = fgetcsv($file, 0, $separateur);
    
    $compteur_lignes = 0;
    
    // Préparation des requêtes d'insertion
    // INSERT IGNORE permet d'éviter l'erreur si on essaie d'insérer 2 fois la même station
    $stmt_station = $db->prepare("INSERT IGNORE INTO Station 
        (id_station_itinerance, code_departement, nom_station, implantation_station, nbre_pdc, adresse_station, latitude, longitude) 
        VALUES (:id_station, :code_dept, :nom, :implantation, :nbre_pdc, :adresse, :lat, :lon)");

    $stmt_pdc = $db->prepare("INSERT IGNORE INTO PDC 
        (id_pdc_itinerance, id_station_itinerance, tarification, puissance_nominale, reservation, accessibilite_pmr, raccordement, restriction_gabarit, implantation_station, horaires, cable_t2_attache, prise_type_ef, prise_type_2, prise_type_combo_ccs, prise_type_autre, prise_type_chademo, condition_acces) 
        VALUES (:id_pdc, :id_station, :tarif, :puissance, :resa, :pmr, :racco, :gabarit, :implant, :horaires, :cable, :ef, :t2, :ccs, :autre, :chademo, :acces)");

    $db->beginTransaction(); // Accélère massivement l'insertion

    while (($row = fgetcsv($file, 0, $separateur)) !== false) {
        if (count($headers) !== count($row)) continue;
        $data = array_combine($headers, $row);

        // --- TRAITEMENT DU DÉPARTEMENT ---
        $code_insee = $data['code_insee_commune'] ?? '';
        $code_dept = 'NC';
        if (strlen($code_insee) >= 2) {
            $prefixe = substr($code_insee, 0, 2);
            // Gestion des DOM-TOM (qui commencent par 97)
            $code_dept = ($prefixe === '97' && strlen($code_insee) >= 3) ? substr($code_insee, 0, 3) : $prefixe;
        }

        // --- INSERTION STATION ---
        $id_station = $data['id_station_itinerance'] ?? null;
        if ($id_station) {
            $stmt_station->execute([
                ':id_station' => $id_station,
                ':code_dept' => $code_dept,
                ':nom' => $data['nom_station'] ?? null,
                ':implantation' => $data['implantation_station'] ?? null,
                ':nbre_pdc' => ($data['nbre_pdc'] !== '') ? (int)$data['nbre_pdc'] : null,
                ':adresse' => $data['adresse_station'] ?? null,
                ':lat' => ($data['consolidated_latitude'] !== '') ? (float)$data['consolidated_latitude'] : null,
                ':lon' => ($data['consolidated_longitude'] !== '') ? (float)$data['consolidated_longitude'] : null
            ]);
        }

        // --- INSERTION PDC ---
        $id_pdc = $data['id_pdc_itinerance'] ?? null;
        if ($id_pdc) {
            $stmt_pdc->execute([
                ':id_pdc' => $id_pdc,
                ':id_station' => $id_station,
                ':tarif' => $data['tarification'] ?? null,
                ':puissance' => ($data['puissance_nominale'] !== '') ? (float)$data['puissance_nominale'] : null,
                ':resa' => $data['reservation'] ?? null,
                ':pmr' => $data['accessibilite_pmr'] ?? null,
                ':racco' => $data['raccordement'] ?? null,
                ':gabarit' => $data['restriction_gabarit'] ?? null,
                ':implant' => $data['implantation_station'] ?? null,
                ':horaires' => $data['horaires'] ?? null,
                ':cable' => $data['cable_t2_attache'] ?? null,
                ':ef' => $data['prise_type_ef'] ?? null,
                ':t2' => $data['prise_type_2'] ?? null,
                ':ccs' => $data['prise_type_combo_ccs'] ?? null,
                ':autre' => $data['prise_type_autre'] ?? null,
                ':chademo' => $data['prise_type_chademo'] ?? null,
                ':acces' => $data['condition_acces'] ?? null
            ]);
        }

        $compteur_lignes++;
    }

    $db->commit(); // On valide l'envoi de toutes les données
    fclose($file);

    echo "<h2 style='color:green;'>🎉 BASE RELATIONNELLE CRÉÉE !</h2>";
    echo "<p>$compteur_lignes lignes du CSV ont été lues, triées, et rangées dans les 3 tables.</p>";

} catch (Exception $e) {
    if (isset($db)) $db->rollBack();
    echo "<h3 style='color:red;'>Erreur : " . $e->getMessage() . "</h3>";
}
?>