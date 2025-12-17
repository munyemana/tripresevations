<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../middleware/auth_middleware.php';
include_once '../models/Reservation.php';
include_once '../models/Trip.php';

$database = new Database();
$db = $database->getConnection();

$auth = new AuthMiddleware($db);
$reservation = new Reservation($db);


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
$data = json_decode(file_get_contents("php://input"));

// Vérifier si l'utilisateur est un client
if($auth_result['role'] !== 'client') {
    http_response_code(403);
    echo json_encode(array("message" => "Seuls les clients peuvent faire des réservations"));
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

if(!empty($data->trip_id) && !empty($data->seat_id)) {
    
    // Récupérer les détails du trajet pour le prix
    $trip_query = "SELECT price FROM trips WHERE id = ?";
    $trip_stmt = $db->prepare($trip_query);
    $trip_stmt->execute([$data->trip_id]);
    $trip = $trip_stmt->fetch(PDO::FETCH_ASSOC);
    
    if(!$trip) {
        http_response_code(404);
        echo json_encode(array("message" => "Trajet non trouvé"));
        exit();
    }
    
    // Récupérer les informations du siège
    $seat_query = "SELECT * FROM seats WHERE id = ?";
    $seat_stmt = $db->prepare($seat_query);
    $seat_stmt->execute([$data->seat_id]);
    $seat = $seat_stmt->fetch(PDO::FETCH_ASSOC);
    
    if(!$seat) {
        http_response_code(404);
        echo json_encode(array("message" => "Siège non trouvé"));
        exit();
    }
    
    // Créer la réservation
    $reservation->client_id = $client_id;
    $reservation->trip_id = $data->trip_id;
    $reservation->seat_id = $data->seat_id;
    $reservation->status = $data->status ?? 'confirmed';
    $reservation->payment_status = $data->payment_status ?? 'pending';
    $reservation->payment_method = $data->payment_method ?? 'cash';
    $reservation->total_amount = $trip['price'];
    $reservation->notes = $data->notes ?? null;
    
    $result = $reservation->create();
    
    if(isset($result['success'])) {
        http_response_code(201);
        echo json_encode(array(
            "message" => "Réservation créée avec succès",
            "reservation_code" => $result['reservation_code'],
            "reservation_id" => $result['reservation_id']
        ));
    } else {
        http_response_code(400);
        echo json_encode(array("message" => $result['error']));
    }
} else {
    http_response_code(400);
    echo json_encode(array("message" => "Données incomplètes"));
}
?>