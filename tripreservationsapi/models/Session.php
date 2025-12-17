<?php
class Session {
    private $conn;
    private $table = "user_sessions";

    public $id;
    public $user_id;
    public $token;
    public $device_info;
    public $created_at;
    public $expires_at;
    public $is_active;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function create() {
        // Générer un token unique
        $this->token = bin2hex(random_bytes(32));
        $this->expires_at = date('Y-m-d H:i:s', strtotime('+30 days'));
        
        $query = "INSERT INTO " . $this->table . " 
                  SET user_id = :user_id, 
                      token = :token, 
                      device_info = :device_info,
                      expires_at = :expires_at";
        
        $stmt = $this->conn->prepare($query);
        
        $stmt->bindParam(":user_id", $this->user_id);
        $stmt->bindParam(":token", $this->token);
        $stmt->bindParam(":device_info", $this->device_info);
        $stmt->bindParam(":expires_at", $this->expires_at);
        
        if($stmt->execute()) {
            return $this->token;
        }
        return false;
    }

    public function validateToken($token) {
        $query = "SELECT s.*, u.role, u.is_active as user_active
                  FROM " . $this->table . " s
                  JOIN users u ON s.user_id = u.id
                  WHERE s.token = ? 
                  AND s.is_active = 1 
                  AND u.is_active = 1
                  AND s.expires_at > NOW()";
        
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(1, $token);
        $stmt->execute();
        
        if($stmt->rowCount() > 0) {
            $row = $stmt->fetch(PDO::FETCH_ASSOC);
            return array(
                "valid" => true,
                "user_id" => $row['user_id'],
                "role" => $row['role']
            );
        }
        return array("valid" => false);
    }

    public function invalidateToken($token) {
        $query = "UPDATE " . $this->table . " 
                  SET is_active = 0 
                  WHERE token = ?";
        
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(1, $token);
        
        return $stmt->execute();
    }

    public function invalidateAllUserTokens($user_id) {
        $query = "UPDATE " . $this->table . " 
                  SET is_active = 0 
                  WHERE user_id = ?";
        
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(1, $user_id);
        
        return $stmt->execute();
    }
}
?>