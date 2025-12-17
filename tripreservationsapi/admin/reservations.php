<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET, PUT, POST, DELETE");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../middleware/auth_middleware.php';
include_once '../models/Reservation.php';
include_once '../models/Client.php';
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
        if(isset($_GET['date_from'])) $filters['date_from'] = $_GET['date_from'];
        if(isset($_GET['date_to'])) $filters['date_to'] = $_GET['date_to'];
        if(isset($_GET['search'])) $filters['search'] = $_GET['search'];
        if(isset($_GET['trip_id'])) $filters['trip_id'] = $_GET['trip_id'];
        if(isset($_GET['payment_status'])) $filters['payment_status'] = $_GET['payment_status'];
        
        if(isset($_GET['stats']) && $_GET['stats'] == 'true') {
            // Récupérer les statistiques
            $stats = $reservation->getReservationStats($company_id, $filters);
            
            http_response_code(200);
            echo json_encode(array(
                "stats" => $stats
            ));
        } elseif(isset($filters['trip_id'])) {
            // Réservations pour un trajet spécifique
            $reservations = $reservation->getTripReservations($filters['trip_id'], $company_id);
            
            http_response_code(200);
            echo json_encode(array(
                "reservations" => $reservations,
                "count" => count($reservations)
            ));
        } else {
            // Toutes les réservations avec statistiques
            $reservations = $reservation->getCompanyReservations($company_id, $filters);
            $stats = $reservation->getReservationStats($company_id, $filters);
            
            http_response_code(200);
            echo json_encode(array(
                "reservations" => $reservations,
                "stats" => $stats,
                "count" => count($reservations)
            ));
        }
        break;
        
    case 'PUT':
        $data = json_decode(file_get_contents("php://input"));
        
        // Mettre à jour le statut
        if(!empty($data->id) && !empty($data->status)) {
            if($reservation->updateStatus($data->id, $company_id, $data->status)) {
                
                // Si c'est un statut d'annulation, libérer le siège
                if($data->status == 'cancelled') {
                    $reservation->releaseSeat($data->id);
                }
                
                // Envoyer une notification au client
                $reservation->notifyClient($data->id, $data->status);
                
                http_response_code(200);
                echo json_encode(array("message" => "Statut de la réservation mis à jour"));
            } else {
                http_response_code(503);
                echo json_encode(array("message" => "Impossible de mettre à jour le statut"));
            }
        } 
        // Mettre à jour le statut de paiement
        elseif(!empty($data->id) && !empty($data->payment_status)) {
            if($reservation->updatePaymentStatus($data->id, $company_id, $data->payment_status)) {
                http_response_code(200);
                echo json_encode(array("message" => "Statut de paiement mis à jour"));
            } else {
                http_response_code(503);
                echo json_encode(array("message" => "Impossible de mettre à jour le statut de paiement"));
            }
        } else {
            http_response_code(400);
            echo json_encode(array("message" => "Données incomplètes"));
        }
        break;
        
    case 'POST':
        $data = json_decode(file_get_contents("php://input"));
        
        // Exporter les données
        if(isset($_GET['export'])) {
            $export_type = $_GET['export'];
            $reservations = $reservation->getCompanyReservations($company_id, (array)$data->filters);
            
            $result = $reservation->exportReservations($reservations, $export_type);
            
            if($result) {
                http_response_code(200);
                echo json_encode(array(
                    "message" => "Export réussi",
                    "file_url" => $result
                ));
            } else {
                http_response_code(500);
                echo json_encode(array("message" => "Erreur lors de l'export"));
            }
        }
        // Envoyer un email
        elseif(!empty($data->reservation_id) && !empty($data->message)) {
            if($reservation->sendEmail($data->reservation_id, $data->message, $company_id)) {
                http_response_code(200);
                echo json_encode(array("message" => "Email envoyé avec succès"));
            } else {
                http_response_code(500);
                echo json_encode(array("message" => "Erreur lors de l'envoi de l'email"));
            }
        } else {
            http_response_code(400);
            echo json_encode(array("message" => "Données incomplètes"));
        }
        break;
        
    case 'DELETE':
        $data = json_decode(file_get_contents("php://input"));
        
        if(!empty($data->id)) {
            if($reservation->deleteReservation($data->id, $company_id)) {
                http_response_code(200);
                echo json_encode(array("message" => "Réservation supprimée"));
            } else {
                http_response_code(503);
                echo json_encode(array("message" => "Impossible de supprimer la réservation"));
            }
        } else {
            http_response_code(400);
            echo json_encode(array("message" => "ID de réservation manquant"));
        }
        break;
        
    default:
        http_response_code(405);
        echo json_encode(array("message" => "Méthode non autorisée"));
}
?>