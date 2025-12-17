<?php
class LoginLog {
    private $conn;
    private $table = "login_logs";

    public $id;
    public $user_id;
    public $ip_address;
    public $user_agent;
    public $attempt_time;
    public $success;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function create() {
        $query = "INSERT INTO " . $this->table . " 
                  SET user_id = :user_id, 
                      ip_address = :ip_address,
                      user_agent = :user_agent,
                      success = :success";
        
        $stmt = $this->conn->prepare($query);
        
        $stmt->bindParam(":user_id", $this->user_id);
        $stmt->bindParam(":ip_address", $this->ip_address);
        $stmt->bindParam(":user_agent", $this->user_agent);
        $stmt->bindParam(":success", $this->success);
        
        return $stmt->execute();
    }

    public function getFailedAttempts($user_id, $minutes = 15) {
        $query = "SELECT COUNT(*) as attempts 
                  FROM " . $this->table . " 
                  WHERE user_id = ? 
                  AND success = 0 
                  AND attempt_time > DATE_SUB(NOW(), INTERVAL ? MINUTE)";
        
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(1, $user_id);
        $stmt->bindParam(2, $minutes);
        $stmt->execute();
        
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        return $row['attempts'];
    }
}
?>