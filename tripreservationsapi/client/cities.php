<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';

$database = new Database();
$db = $database->getConnection();

$query = "SELECT c.*, 
                 COUNT(DISTINCT s.id) as stations_count,
                 COUNT(DISTINCT t.id) as active_trips
          FROM cities c
          LEFT JOIN stations s ON c.id = s.city_id
          LEFT JOIN trips t ON s.id IN (t.departure_station_id, t.arrival_station_id) 
                   AND t.status = 'scheduled' 
                   AND t.departure_time > NOW()
          GROUP BY c.id
          ORDER BY c.name";

$stmt = $db->prepare($query);
$stmt->execute();

$cities = [];
while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
    $cities[] = $row;
}

http_response_code(200);
echo json_encode(array(
    "cities" => $cities,
    "count" => count($cities)
));
?>