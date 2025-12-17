<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/database.php';
include_once '../models/User.php';
include_once '../models/Client.php';
include_once '../models/Company.php';
include_once '../models/Admin.php';

$database = new Database();
$db = $database->getConnection();

$user = new User($db);
$client = new Client($db);
$company = new Company($db);

$data = json_decode(file_get_contents("php://input"));

if(
    !empty($data->email) &&
    !empty($data->password) &&
    !empty($data->role) &&
    in_array($data->role, ['client', 'admin'])
) {
    // Vérifier si l'email existe déjà
    $user->email = $data->email;
    if($user->emailExists()) {
        http_response_code(400);
        echo json_encode(array("message" => "Cet email est déjà utilisé."));
        exit();
    }

    $user->email = $data->email;
    $user->password = $data->password;
    $user->role = $data->role;

    // Créer l'utilisateur
    $user_id = $user->create();
    
    if($user_id) {
        if($data->role == 'client') {
            // Inscription client
            if(
                !empty($data->first_name) &&
                !empty($data->last_name) &&
                !empty($data->phone) &&
                !empty($data->cin)
            ) {
                $client->user_id = $user_id;
                $client->first_name = $data->first_name;
                $client->last_name = $data->last_name;
                $client->phone = $data->phone;
                $client->cin = $data->cin;
                $client->date_of_birth = $data->date_of_birth ?? null;
                $client->address = $data->address ?? null;

                if($client->create()) {
                    http_response_code(201);
                    echo json_encode(array(
                        "message" => "Compte client créé avec succès.",
                        "user_id" => $user_id,
                        "role" => "client"
                    ));
                } else {
                    // Supprimer l'utilisateur si création client échoue
                    $db->query("DELETE FROM users WHERE id = $user_id");
                    http_response_code(503);
                    echo json_encode(array("message" => "Impossible de créer le compte client."));
                }
            } else {
                http_response_code(400);
                echo json_encode(array("message" => "Données client incomplètes."));
            }
        } 
        else if($data->role == 'admin') {
            // Inscription admin avec compagnie
            if(
                !empty($data->company_name) &&
                !empty($data->rc_number) &&
                !empty($data->phone) &&
                !empty($data->address) &&
                !empty($data->first_name) &&
                !empty($data->last_name)
            ) {
                // Créer la compagnie
                $company->user_id = $user_id;
                $company->company_name = $data->company_name;
                $company->rc_number = $data->rc_number;
                $company->tax_id = $data->tax_id ?? null;
                $company->phone = $data->phone;
                $company->address = $data->address;
                $company->email = $data->company_email ?? null;
                $company->website = $data->website ?? null;
                $company->description = $data->description ?? null;

                if($company->create()) {
                    $company_id = $db->lastInsertId();
                    
                    // Créer l'admin
                    $admin = new Admin($db);
                    $admin->user_id = $user_id;
                    $admin->company_id = $company_id;
                    $admin->first_name = $data->first_name;
                    $admin->last_name = $data->last_name;
                    $admin->phone = $data->admin_phone ?? $data->phone;
                    $admin->position = $data->position ?? "Administrateur";

                    if($admin->create()) {
                        http_response_code(201);
                        echo json_encode(array(
                            "message" => "Compte administrateur et compagnie créés avec succès.",
                            "user_id" => $user_id,
                            "company_id" => $company_id,
                            "role" => "admin"
                        ));
                    } else {
                        // Supprimer en cas d'erreur
                        $db->query("DELETE FROM companies WHERE id = $company_id");
                        $db->query("DELETE FROM users WHERE id = $user_id");
                        http_response_code(503);
                        echo json_encode(array("message" => "Impossible de créer le compte administrateur."));
                    }
                } else {
                    $db->query("DELETE FROM users WHERE id = $user_id");
                    http_response_code(503);
                    echo json_encode(array("message" => "Impossible de créer la compagnie."));
                }
            } else {
                http_response_code(400);
                echo json_encode(array("message" => "Données administrateur/compagnie incomplètes."));
            }
        }
    } else {
        http_response_code(503);
        echo json_encode(array("message" => "Impossible de créer l'utilisateur."));
    }
} else {
    http_response_code(400);
    echo json_encode(array("message" => "Données incomplètes."));
}
?>