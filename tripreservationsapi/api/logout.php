<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../models/Session.php';

$database = new Database();
$db = $database->getConnection();

$session = new Session($db);

$data = json_decode(file_get_contents("php://input"));

if(!empty($data->token)) {
    if($session->invalidateToken($data->token)) {
        http_response_code(200);
        echo json_encode(array("message" => "Déconnexion réussie."));
    } else {
        http_response_code(503);
        echo json_encode(array("message" => "Impossible de se déconnecter."));
    }
} else {
    http_response_code(400);
    echo json_encode(array("message" => "Token manquant."));
}
?>