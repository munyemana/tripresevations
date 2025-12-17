<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../models/User.php';
include_once '../models/Session.php';
include_once '../models/LoginLog.php';

$database = new Database();
$db = $database->getConnection();

$user = new User($db);
$session = new Session($db);
$loginLog = new LoginLog($db);

$data = json_decode(file_get_contents("php://input"));

// Récupérer les informations de l'appareil
$ip_address = $_SERVER['REMOTE_ADDR'] ?? '0.0.0.0';
$user_agent = $_SERVER['HTTP_USER_AGENT'] ?? '';

if(!empty($data->email) && !empty($data->password)) {
    // Vérifier l'existence de l'utilisateur
    $user->email = $data->email;
    
    // Vérifier les tentatives échouées
    $loginLog->user_id = $user->id ?? null;
    $failedAttempts = $loginLog->getFailedAttempts($user->id ?? 0);
    
    if($failedAttempts >= 5) {
        http_response_code(429);
        echo json_encode(array(
            "message" => "Trop de tentatives de connexion. Veuillez réessayer dans 15 minutes."
        ));
        exit();
    }
    
    // Tentative de connexion
    $login_result = $user->login($data->password);
    
    // Enregistrer la tentative
    $loginLog->user_id = $login_result['user_id'] ?? 0;
    $loginLog->ip_address = $ip_address;
    $loginLog->user_agent = $user_agent;
    $loginLog->success = isset($login_result['success']) && $login_result['success'];
    $loginLog->create();
    
    if(isset($login_result['success']) && $login_result['success']) {
        // Créer une session
        $session->user_id = $login_result['user_id'];
        $session->device_info = json_encode(array(
            'ip' => $ip_address,
            'user_agent' => $user_agent,
            'platform' => $data->platform ?? 'unknown'
        ));
        
        $token = $session->create();
        
        if($token) {
            // Récupérer le profil complet
            $profile = $user->getUserProfile($login_result['user_id'], $login_result['role']);
            
            http_response_code(200);
            echo json_encode(array(
                "message" => "Connexion réussie.",
                "token" => $token,
                "user" => array(
                    "id" => $profile['id'],
                    "email" => $profile['email'],
                    "role" => $profile['role'],
                    "first_name" => $profile['first_name'] ?? null,
                    "last_name" => $profile['last_name'] ?? null,
                    "phone" => $profile['phone'] ?? null,
                    // Données spécifiques selon le rôle
                    "company_name" => $profile['company_name'] ?? null,
                    "company_logo" => $profile['logo_url'] ?? null
                ),
                "expires_at" => $session->expires_at
            ));
        } else {
            http_response_code(503);
            echo json_encode(array("message" => "Impossible de créer la session."));
        }
    } else {
        http_response_code(401);
        echo json_encode(array("message" => $login_result['error'] ?? "Échec de la connexion."));
    }
} else {
    http_response_code(400);
    echo json_encode(array("message" => "Email et mot de passe requis."));
}
?>