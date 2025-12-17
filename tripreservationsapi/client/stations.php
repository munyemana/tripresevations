<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';

$database = new Database();
$db = $database->getConnection();

$city_id = isset($_GET['city_id']) ? $_GET['city_id'] : null;

if($city_id) {
    $query = "SELECT s.*, c.name as city_name
              FROM stations s
              JOIN cities c ON s.city_id = c.id
              WHERE s.city_id = ?
              ORDER BY s.name";
    
    $stmt = $db->prepare($query);
    $stmt->execute([$city_id]);
} else {
    $query = "SELECT s.*, c.name as city_name
              FROM stations s
              JOIN cities c ON s.city_id = c.id
              ORDER BY c.name, s.name";
    
    $stmt = $db->prepare($query);
    $stmt->execute();
}

$stations = [];
while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
    $stations[] = $row;
}

http_response_code(200);
echo json_encode(array(
    "stations" => $stations,
    "count" => count($stations)
));
?>