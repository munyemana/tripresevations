<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../models/Session.php';
include_once '../models/User.php';

$database = new Database();
$db = $database->getConnection();

$session = new Session($db);
$user = new User($db);

$data = json_decode(file_get_contents("php://input"));

if(!empty($data->token)) {
    $validation = $session->validateToken($data->token);
    
    if($validation['valid']) {
        // Récupérer les informations utilisateur
        $profile = $user->getUserProfile($validation['user_id'], $validation['role']);
        
        http_response_code(200);
        echo json_encode(array(
            "valid" => true,
            "user" => array(
                "id" => $profile['id'],
                "email" => $profile['email'],
                "role" => $profile['role'],
                "first_name" => $profile['first_name'] ?? null,
                "last_name" => $profile['last_name'] ?? null,
                "phone" => $profile['phone'] ?? null,
                "company_name" => $profile['company_name'] ?? null,
                "company_logo" => $profile['logo_url'] ?? null
            )
        ));
    } else {
        http_response_code(401);
        echo json_encode(array(
            "valid" => false,
            "message" => "Session invalide ou expirée."
        ));
    }
} else {
    http_response_code(400);
    echo json_encode(array("message" => "Token manquant."));
}
?>