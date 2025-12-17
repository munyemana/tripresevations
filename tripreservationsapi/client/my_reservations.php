<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../middleware/auth_middleware.php';

$database = new Database();
$db = $database->getConnection();

$auth = new AuthMiddleware($db);

$token = null;

// 1. Essayer via getallheaders (le plus fiable ici)
$headers = getallheaders();
$headers = array_change_key_case($headers, CASE_LOWER);

if (isset($headers['authorization'])) {
    $token = $headers['authorization'];
}

// 2. Fallback (serveurs compatibles)
elseif (isset($_SERVER['HTTP_AUTHORIZATION'])) {
    $token = $_SERVER['HTTP_AUTHORIZATION'];
}

// Nettoyage Bearer
if ($token) {
    $token = preg_replace('/Bearer\s+/i', '', $token);
}

include_once '../utils/logger.php';

appLog('Headers reçus', getallheaders());
appLog('HTTP_AUTHORIZATION', [
    'value' => $_SERVER['HTTP_AUTHORIZATION'] ?? null
]);
appLog('Token final', [
    'token' => $token
]);
$auth_result = $auth->authenticate($token);

if(!$auth_result['authenticated']) {
    http_response_code(401);
    echo json_encode(array("message" => $auth_result['message']));
    exit();
}

$user_id = $auth_result['user_id'];

// Vérifier si l'utilisateur est un client
if($auth_result['role'] !== 'client') {
    http_response_code(403);
    echo json_encode(array("message" => "Accès non autorisé"));
    exit();
}

// Récupérer l'ID du client
$query = "SELECT id FROM clients WHERE user_id = ?";
$stmt = $db->prepare($query);
$stmt->execute([$user_id]);
$client = $stmt->fetch(PDO::FETCH_ASSOC);

if(!$client) {
    http_response_code(404);
    echo json_encode(array("message" => "Client non trouvé"));
    exit();
}

$client_id = $client['id'];

// Récupérer les réservations
$reservations_query = "
SELECT r.*, 
       s.seat_number,
       t.departure_time,
       t.estimated_arrival_time,
       t.status AS trip_status,
       t.delay_minutes,
       b.bus_number,
       ds.name AS departure_station,
       dc.name AS departure_city,
       arr.name AS arrival_station,
       ac.name AS arrival_city,
       comp.company_name,
       comp.logo_url AS company_logo
FROM reservations r
JOIN seats s ON r.seat_id = s.id
JOIN trips t ON r.trip_id = t.id
JOIN buses b ON t.bus_id = b.id
JOIN stations ds ON t.departure_station_id = ds.id
JOIN cities dc ON ds.city_id = dc.id
JOIN stations arr ON t.arrival_station_id = arr.id
JOIN cities ac ON arr.city_id = ac.id
JOIN companies comp ON t.company_id = comp.id
WHERE r.client_id = ?
ORDER BY r.reservation_date DESC
";

    
$stmt = $db->prepare($reservations_query);
$stmt->execute([$client_id]);

$reservations = [];
while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
    $reservations[] = $row;
}

http_response_code(200);
echo json_encode(array(
    "reservations" => $reservations,
    "count" => count($reservations)
));
?>