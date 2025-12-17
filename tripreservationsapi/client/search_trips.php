<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../models/Trip.php';

$database = new Database();
$db = $database->getConnection();
$trip = new Trip($db);

$data = json_decode(file_get_contents("php://input"));

if(!empty($data->departure_station_id) && !empty($data->arrival_station_id) && !empty($data->departure_date)) {
    
    $filters = [
        'departure_station_id' => $data->departure_station_id,
        'arrival_station_id' => $data->arrival_station_id,
        'date_from' => $data->departure_date,
        'date_to' => $data->departure_date,
        'status' => 'scheduled'
    ];
    
    // Récupérer tous les trajets (sans restriction de compagnie)
   $query = "
SELECT t.*, 
       b.bus_number, b.plate_number, b.capacity, b.amenities AS bus_amenities,
       ds.name AS departure_station, ds.address AS departure_address,
       dc.name AS departure_city,
       arr.name AS arrival_station, arr.address AS arrival_address,
       ac.name AS arrival_city,
       comp.company_name, comp.phone AS company_phone,
       comp.logo_url AS company_logo,
       COUNT(DISTINCT r.id) AS booked_seats
FROM trips t
JOIN buses b ON t.bus_id = b.id
JOIN companies comp ON t.company_id = comp.id
JOIN stations ds ON t.departure_station_id = ds.id
JOIN cities dc ON ds.city_id = dc.id
JOIN stations arr ON t.arrival_station_id = arr.id
JOIN cities ac ON arr.city_id = ac.id
LEFT JOIN reservations r ON t.id = r.trip_id AND r.status = 'confirmed'
WHERE t.departure_station_id = ?
  AND t.arrival_station_id = ?
  AND DATE(t.departure_time) = ?
  AND t.status = 'scheduled'
GROUP BY t.id
ORDER BY t.departure_time
";

    
    $stmt = $db->prepare($query);
    $stmt->execute([
        $data->departure_station_id,
        $data->arrival_station_id,
        $data->departure_date
    ]);
    
    $trips = [];
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $trips[] = $row;
    }
    
    http_response_code(200);
    echo json_encode(array(
        "trips" => $trips,
        "count" => count($trips)
    ));
} else {
    http_response_code(400);
    echo json_encode(array("message" => "Données de recherche incomplètes"));
}
?>