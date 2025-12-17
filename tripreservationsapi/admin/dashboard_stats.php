<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../middleware/auth_middleware.php';
include_once '../models/Bus.php';
include_once '../models/Trip.php';
include_once '../models/Reservation.php';

$database = new Database();
$db = $database->getConnection();

$auth = new AuthMiddleware($db);

// Récupérer le token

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
// Vérifier l'authentification et le rôle admin
$auth_result = $auth->requireRole($token, 'admin');

if(!$auth_result['authenticated']) {
    http_response_code(401);
    echo json_encode(array("message" => $auth_result['message']));
    exit();
}

$user_id = $auth_result['user_id'];

// Récupérer l'ID de la compagnie
$query = "SELECT c.id as company_id 
          FROM companies c 
          WHERE c.user_id = ?";
$stmt = $db->prepare($query);
$stmt->execute([$user_id]);
$company = $stmt->fetch(PDO::FETCH_ASSOC);

if(!$company) {
    http_response_code(404);
    echo json_encode(array("message" => "Compagnie non trouvée"));
    exit();
}

$company_id = $company['company_id'];

// Initialiser les modèles
$bus = new Bus($db);
$trip = new Trip($db);
$reservation = new Reservation($db);

// Récupérer les statistiques
$bus_stats = $bus->getBusStats($company_id);
$today_trip_stats = $trip->getTripStats($company_id, 'today');
$week_trip_stats = $trip->getTripStats($company_id, 'week');
$today_reservation_stats = $reservation->getReservationStats($company_id, 'today');

// Récupérer les trajets aujourd'hui
$today_trips = $trip->getCompanyTrips($company_id, [
    'date_from' => date('Y-m-d'),
    'date_to' => date('Y-m-d'),
    'limit' => 5
]);

// Récupérer les réservations récentes
$recent_reservations = $reservation->getCompanyReservations($company_id, [
    'limit' => 5
]);

http_response_code(200);
echo json_encode(array(
    "stats" => array(
        "buses" => $bus_stats,
        "trips_today" => $today_trip_stats,
        "trips_week" => $week_trip_stats,
        "reservations_today" => $today_reservation_stats
    ),
    "today_trips" => $today_trips,
    "recent_reservations" => $recent_reservations
));
?>