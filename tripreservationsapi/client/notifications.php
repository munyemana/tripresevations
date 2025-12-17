<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET, PUT");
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

$method = $_SERVER['REQUEST_METHOD'];

switch($method) {
    case 'GET':
        $query = "SELECT * FROM client_notifications 
                  WHERE client_id = ? 
                  ORDER BY created_at DESC";
        
        $stmt = $db->prepare($query);
        $stmt->execute([$client_id]);
        
        $notifications = [];
        while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
            $notifications[] = $row;
        }
        
        // Compter les notifications non lues
        $unread_query = "SELECT COUNT(*) as unread_count 
                         FROM client_notifications 
                         WHERE client_id = ? AND is_read = 0";
        
        $unread_stmt = $db->prepare($unread_query);
        $unread_stmt->execute([$client_id]);
        $unread_count = $unread_stmt->fetch(PDO::FETCH_ASSOC)['unread_count'];
        
        http_response_code(200);
        echo json_encode(array(
            "notifications" => $notifications,
            "unread_count" => $unread_count
        ));
        break;
        
    case 'PUT':
        $data = json_decode(file_get_contents("php://input"));
        
        if(isset($data->notification_id) && isset($data->is_read)) {
            $query = "UPDATE client_notifications 
                      SET is_read = ?, read_at = NOW() 
                      WHERE id = ? AND client_id = ?";
            
            $stmt = $db->prepare($query);
            $stmt->execute([$data->is_read, $data->notification_id, $client_id]);
            
            if($stmt->rowCount() > 0) {
                http_response_code(200);
                echo json_encode(array("message" => "Notification mise à jour"));
            } else {
                http_response_code(404);
                echo json_encode(array("message" => "Notification non trouvée"));
            }
        } else if(isset($data->mark_all_as_read) && $data->mark_all_as_read) {
            $query = "UPDATE client_notifications 
                      SET is_read = 1, read_at = NOW() 
                      WHERE client_id = ? AND is_read = 0";
            
            $stmt = $db->prepare($query);
            $stmt->execute([$client_id]);
            
            http_response_code(200);
            echo json_encode(array("message" => "Toutes les notifications marquées comme lues"));
        } else {
            http_response_code(400);
            echo json_encode(array("message" => "Données incomplètes"));
        }
        break;
        
    default:
        http_response_code(405);
        echo json_encode(array("message" => "Méthode non autorisée"));
}
?>