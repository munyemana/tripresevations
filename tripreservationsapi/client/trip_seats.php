<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

include_once '../config/database.php';

$database = new Database();
$db = $database->getConnection();

if (!isset($_GET['trip_id'])) {
    http_response_code(400);
    echo json_encode(["message" => "trip_id manquant"]);
    exit;
}

$trip_id = intval($_GET['trip_id']);

$query = "
SELECT s.id,
       s.seat_number,
       CASE
           WHEN r.id IS NULL THEN 'available'
           ELSE r.status
       END AS status
FROM seats s
LEFT JOIN reservations r 
       ON s.id = r.seat_id 
       AND r.trip_id = ?
       AND r.status IN ('pending', 'confirmed')
ORDER BY s.seat_number
";

$stmt = $db->prepare($query);
$stmt->execute([$trip_id]);

$seats = $stmt->fetchAll(PDO::FETCH_ASSOC);

echo json_encode([
    "seats" => $seats,
    "count" => count($seats)
]);
