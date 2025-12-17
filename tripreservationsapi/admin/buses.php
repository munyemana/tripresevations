<?php
//buses
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../middleware/auth_middleware.php';
include_once '../models/Bus.php';

$database = new Database();
$db = $database->getConnection();

$auth = new AuthMiddleware($db);
$bus = new Bus($db);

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
        // Récupérer les filtres
        $filters = array();
        if(isset($_GET['status'])) $filters['status'] = $_GET['status'];
        if(isset($_GET['search'])) $filters['search'] = $_GET['search'];
        
        $buses = $bus->getCompanyBuses($company_id, $filters);
        
        http_response_code(200);
        echo json_encode(array(
            "buses" => $buses,
            "count" => count($buses)
        ));
        break;
        
    case 'POST':
        $data = json_decode(file_get_contents("php://input"));
        
        if(!empty($data->bus_number) && !empty($data->plate_number) && !empty($data->capacity)) {
            $bus->company_id = $company_id;
            $bus->bus_number = $data->bus_number;
            $bus->plate_number = $data->plate_number;
            $bus->brand = $data->brand ?? null;
            $bus->model = $data->model ?? null;
            $bus->year = $data->year ?? null;
            $bus->capacity = $data->capacity;
            $bus->amenities = $data->amenities ?? null;
            $bus->status = $data->status ?? 'active';
            
            if($bus->create()) {
                http_response_code(201);
                echo json_encode(array(
                    "message" => "Bus créé avec succès",
                    "bus_id" => $bus->id
                ));
            } else {
                http_response_code(503);
                echo json_encode(array("message" => "Impossible de créer le bus"));
            }
        } else {
            http_response_code(400);
            echo json_encode(array("message" => "Données incomplètes"));
        }
        break;
        
    case 'PUT':
        $data = json_decode(file_get_contents("php://input"));
        
        if(!empty($data->id)) {
            $bus->id = $data->id;
            $bus->company_id = $company_id;
            $bus->bus_number = $data->bus_number ?? null;
            $bus->plate_number = $data->plate_number ?? null;
            $bus->brand = $data->brand ?? null;
            $bus->model = $data->model ?? null;
            $bus->year = $data->year ?? null;
            $bus->capacity = $data->capacity ?? null;
            $bus->amenities = $data->amenities ?? null;
            $bus->status = $data->status ?? null;
            
            if($bus->update()) {
                http_response_code(200);
                echo json_encode(array("message" => "Bus mis à jour avec succès"));
            } else {
                http_response_code(503);
                echo json_encode(array("message" => "Impossible de mettre à jour le bus"));
            }
        } else {
            http_response_code(400);
            echo json_encode(array("message" => "ID du bus manquant"));
        }
        break;
        
    case 'DELETE':
        $data = json_decode(file_get_contents("php://input"));
        
        if(!empty($data->id)) {
            $bus->id = $data->id;
            $bus->company_id = $company_id;
            
            if($bus->delete()) {
                http_response_code(200);
                echo json_encode(array("message" => "Bus supprimé avec succès"));
            } else {
                http_response_code(503);
                echo json_encode(array("message" => "Impossible de supprimer le bus"));
            }
        } else {
            http_response_code(400);
            echo json_encode(array("message" => "ID du bus manquant"));
        }
        break;
        
    default:
        http_response_code(405);
        echo json_encode(array("message" => "Méthode non autorisée"));
}
?>