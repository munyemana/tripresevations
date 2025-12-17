<?php
class User {
    private $conn;
    private $table = "users";

    public $id;
    public $email;
    public $password;
    public $role;
    public $created_at;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function create() {
        $query = "INSERT INTO " . $this->table . " 
                  SET email = :email, password = :password, role = :role";
        
        $stmt = $this->conn->prepare($query);
        
        $this->email = htmlspecialchars(strip_tags($this->email));
        $this->role = htmlspecialchars(strip_tags($this->role));
        
        $hashed_password = password_hash($this->password, PASSWORD_BCRYPT);
        
        $stmt->bindParam(":email", $this->email);
        $stmt->bindParam(":password", $hashed_password);
        $stmt->bindParam(":role", $this->role);
        
        if($stmt->execute()) {
            return $this->conn->lastInsertId();
        }
        return false;
    }

    public function emailExists() {
        $query = "SELECT id, email, password, role FROM " . $this->table . " 
                  WHERE email = ? LIMIT 0,1";
        
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(1, $this->email);
        $stmt->execute();
        
        return $stmt->rowCount() > 0;
    }


public function login($password) {
        $query = "SELECT id, email, password, role, is_active FROM " . $this->table . " 
                  WHERE email = ? LIMIT 0,1";
        
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(1, $this->email);
        $stmt->execute();
        
        if($stmt->rowCount() > 0) {
            $row = $stmt->fetch(PDO::FETCH_ASSOC);
            
            // Vérifier si le compte est actif
            if(!$row['is_active']) {
                return array("error" => "Votre compte est désactivé");
            }
            
            // Vérifier le mot de passe
            if(password_verify($password, $row['password'])) {
                $this->id = $row['id'];
                $this->role = $row['role'];
                
                return array(
                    "success" => true,
                    "user_id" => $row['id'],
                    "email" => $row['email'],
                    "role" => $row['role']
                );
            }
        }
        
        return array("error" => "Email ou mot de passe incorrect");
    }

    public function getUserProfile($user_id, $role) {
        if($role == 'client') {
            $query = "SELECT u.id, u.email, u.role, u.created_at,
                             c.first_name, c.last_name, c.phone, c.cin, 
                             c.date_of_birth, c.address
                      FROM users u
                      LEFT JOIN clients c ON u.id = c.user_id
                      WHERE u.id = ?";
        } else if($role == 'admin') {
            $query = "SELECT u.id, u.email, u.role, u.created_at,
                             a.first_name, a.last_name, a.phone, a.position,
                             comp.company_name, comp.rc_number, comp.phone as company_phone,
                             comp.address as company_address, comp.email as company_email,
                             comp.logo_url, comp.description
                      FROM users u
                      LEFT JOIN admins a ON u.id = a.user_id
                      LEFT JOIN companies comp ON a.company_id = comp.id
                      WHERE u.id = ?";
        } else {
            return null;
        }
        
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(1, $user_id);
        $stmt->execute();
        
        return $stmt->fetch(PDO::FETCH_ASSOC);
    }


}
?>