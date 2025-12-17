<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../models/Trip.php';

$database = new Database();
$db = $database->getConnection();
$trip = new Trip($db);

$trip_id = isset($_GET['trip_id']) ? $_GET['trip_id'] : null;

if($trip_id) {
    $query = "SELECT t.*, 
                     b.bus_number, b.plate_number, b.capacity, b.amenities as bus_amenities,
                     ds.name as departure_station, ds.address as departure_address, ds.phone as departure_phone,
                     dc.name as departure_city,
                     ass.name as arrival_station, ass.address as arrival_address, ass.phone as arrival_phone,
                     ac.name as arrival_city,
                     comp.company_name, comp.phone as company_phone, comp.email as company_email,
                     comp.logo_url as company_logo, comp.description as company_description
              FROM trips t
              JOIN buses b ON t.bus_id = b.id
              JOIN companies comp ON t.company_id = comp.id
              JOIN stations ds ON t.departure_station_id = ds.id
              JOIN cities dc ON ds.city_id = dc.id
              JOIN stations ass ON t.arrival_station_id = ass.id
              JOIN cities ac ON ass.city_id = ac.id
              WHERE t.id = ?";
    
    $stmt = $db->prepare($query);
    $stmt->execute([$trip_id]);
    
    $trip_details = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if($trip_details) {
        // Récupérer les sièges disponibles
        $seats_query = "SELECT s.*, 
                               CASE WHEN r.id IS NOT NULL AND r.status = 'confirmed' THEN 0 ELSE 1 END as is_available
                        FROM seats s
                        LEFT JOIN reservations r ON s.id = r.seat_id AND r.trip_id = ?
                        WHERE s.bus_id = ?
                        ORDER BY CAST(s.seat_number AS UNSIGNED)";
        
        $seats_stmt = $db->prepare($seats_query);
        $seats_stmt->execute([$trip_id, $trip_details['bus_id']]);
        $seats = $seats_stmt->fetchAll(PDO::FETCH_ASSOC);
        
        $trip_details['seats'] = $seats;
        $trip_details['available_seats_count'] = array_sum(array_column($seats, 'is_available'));
        
        http_response_code(200);
        echo json_encode(array(
            "success" => true,
            "trip" => $trip_details
        ));
    } else {
        http_response_code(404);
        echo json_encode(array(
            "success" => false,
            "message" => "Trajet non trouvé"
        ));
    }
} else {
    http_response_code(400);
    echo json_encode(array("message" => "ID du trajet manquant"));
}
?>