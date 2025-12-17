<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-AllowHeaders, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../middleware/auth_middleware.php';
include_once '../models/Trip.php';
include_once '../models/Alert.php';
include_once '../models/Bus.php';
include_once '../models/Station.php';

$database = new Database();
$db = $database->getConnection();

$auth = new AuthMiddleware($db);
$trip = new Trip($db);
$alert = new Alert($db);
$bus = new Bus($db);
$station = new Station($db);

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

$method = $_SERVER['REQUEST_METHOD'];

switch($method) {
    case 'GET':
        // Récupérer les ressources nécessaires
        if(isset($_GET['resource'])) {
            $resource = $_GET['resource'];
            
            switch($resource) {
                case 'buses':
                    $buses = $bus->getCompanyBuses($company_id, array('status' => 'active'));
                    echo json_encode(array("buses" => $buses));
                    break;
                    
                case 'stations':
                    $stations = $station->getAllWithCities();
                    echo json_encode(array("stations" => $stations));
                    break;
                    
                case 'cities':
                    $query = "SELECT * FROM cities ORDER BY name";
                    $stmt = $db->prepare($query);
                    $stmt->execute();
                    $cities = $stmt->fetchAll(PDO::FETCH_ASSOC);
                    echo json_encode(array("cities" => $cities));
                    break;
                    
                case 'stats':
                    $stats = $trip->getTripStats($company_id);
                    echo json_encode(array("stats" => $stats));
                    break;
                    
                default:
                    http_response_code(400);
                    echo json_encode(array("message" => "Ressource non reconnue"));
            }
        } else {
            // Récupérer les trajets avec filtres
            $filters = array();
            if(isset($_GET['status'])) $filters['status'] = $_GET['status'];
            if(isset($_GET['date_from'])) $filters['date_from'] = $_GET['date_from'];
            if(isset($_GET['date_to'])) $filters['date_to'] = $_GET['date_to'];
            if(isset($_GET['search'])) $filters['search'] = $_GET['search'];
            
            $trips = $trip->getCompanyTrips($company_id, $filters);
            
            http_response_code(200);
            echo json_encode(array(
                "trips" => $trips,
                "count" => count($trips)
            ));
        }
        break;
        
    case 'POST':
        $data = json_decode(file_get_contents("php://input"));
        
        // Créer un nouveau trajet
        if(!empty($data->bus_id) && !empty($data->departure_station_id) && 
           !empty($data->arrival_station_id) && !empty($data->departure_time) &&
           !empty($data->estimated_arrival_time) && !empty($data->price)) {
            
            $trip->company_id = $company_id;
            $trip->bus_id = $data->bus_id;
            $trip->departure_station_id = $data->departure_station_id;
            $trip->arrival_station_id = $data->arrival_station_id;
            $trip->departure_time = $data->departure_time;
            $trip->estimated_arrival_time = $data->estimated_arrival_time;
            $trip->price = $data->price;
            $trip->available_seats = $data->available_seats ?? $data->capacity ?? 50;
            $trip->status = $data->status ?? 'scheduled';
            
            $result = $trip->create();
            
            if(isset($result['success'])) {
                // Créer automatiquement les sièges
                $trip->createSeats($result['trip_id'], $data->bus_id, $data->available_seats ?? $data->capacity ?? 50);
                
                http_response_code(201);
                echo json_encode(array(
                    "message" => "Trajet créé avec succès",
                    "trip_id" => $result['trip_id']
                ));
            } else {
                http_response_code(400);
                echo json_encode(array("message" => $result['error']));
            }
        } else {
            http_response_code(400);
            echo json_encode(array("message" => "Données incomplètes"));
        }
        break;
        
    case 'PUT':
        $data = json_decode(file_get_contents("php://input"));
        
        if(!empty($data->id)) {
            $trip->id = $data->id;
            $trip->company_id = $company_id;
            
            // Mise à jour du statut
            if(!empty($data->status)) {
                if($trip->updateStatus($data->status)) {
                    // Créer une alerte si nécessaire
                    if(in_array($data->status, array('delayed', 'cancelled', 'boarding', 'departed'))) {
                        $alert->createStatusAlert($company_id, $data->id, $data->status, $data->alert_message ?? '');
                    }
                    
                    http_response_code(200);
                    echo json_encode(array("message" => "Statut mis à jour avec succès"));
                } else {
                    http_response_code(503);
                    echo json_encode(array("message" => "Impossible de mettre à jour le statut"));
                }
            }
            // Mise à jour du retard
            elseif(isset($data->delay_minutes)) {
                $trip->delay_minutes = $data->delay_minutes;
                
                if($trip->updateDelay()) {
                    // Créer une alerte pour les clients
                    if($data->delay_minutes > 0) {
                        $alert->createDelayAlert($company_id, $data->id, $data->delay_minutes, $data->delay_reason ?? '');
                    }
                    
                    http_response_code(200);
                    echo json_encode(array("message" => "Retard mis à jour avec succès"));
                } else {
                    http_response_code(503);
                    echo json_encode(array("message" => "Impossible de mettre à jour le retard"));
                }
            } 
            // Mise à jour générale
            else {
                $trip->departure_station_id = $data->departure_station_id ?? null;
                $trip->arrival_station_id = $data->arrival_station_id ?? null;
                $trip->departure_time = $data->departure_time ?? null;
                $trip->estimated_arrival_time = $data->estimated_arrival_time ?? null;
                $trip->price = $data->price ?? null;
                $trip->status = $data->status ?? null;
                $trip->actual_arrival_time = $data->actual_arrival_time ?? null;
                $trip->available_seats = $data->available_seats ?? null;
                
                if($trip->update()) {
                    http_response_code(200);
                    echo json_encode(array("message" => "Trajet mis à jour avec succès"));
                } else {
                    http_response_code(503);
                    echo json_encode(array("message" => "Impossible de mettre à jour le trajet"));
                }
            }
        } else {
            http_response_code(400);
            echo json_encode(array("message" => "ID du trajet manquant"));
        }
        break;
        
    case 'DELETE':
        $data = json_decode(file_get_contents("php://input"));
        
        if(!empty($data->id)) {
            if($trip->delete($data->id, $company_id)) {
                http_response_code(200);
                echo json_encode(array("message" => "Trajet supprimé avec succès"));
            } else {
                http_response_code(503);
                echo json_encode(array("message" => "Impossible de supprimer le trajet"));
            }
        } else {
            http_response_code(400);
            echo json_encode(array("message" => "ID du trajet manquant"));
        }
        break;
        
    default:
        http_response_code(405);
        echo json_encode(array("message" => "Méthode non autorisée"));
}
?>