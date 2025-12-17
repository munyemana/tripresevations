<?php
class Admin {
    private $conn;
    private $table = "admins";

    public $id;
    public $user_id;
    public $company_id;
    public $first_name;
    public $last_name;
    public $phone;
    public $position;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function create() {
        $query = "INSERT INTO " . $this->table . " 
                  SET user_id = :user_id, 
                      company_id = :company_id, 
                      first_name = :first_name, 
                      last_name = :last_name, 
                      phone = :phone, 
                      position = :position";
        
        $stmt = $this->conn->prepare($query);
        
        $this->first_name = htmlspecialchars(strip_tags($this->first_name));
        $this->last_name = htmlspecialchars(strip_tags($this->last_name));
        $this->phone = htmlspecialchars(strip_tags($this->phone));
        $this->position = htmlspecialchars(strip_tags($this->position));
        
        $stmt->bindParam(":user_id", $this->user_id);
        $stmt->bindParam(":company_id", $this->company_id);
        $stmt->bindParam(":first_name", $this->first_name);
        $stmt->bindParam(":last_name", $this->last_name);
        $stmt->bindParam(":phone", $this->phone);
        $stmt->bindParam(":position", $this->position);
        
        return $stmt->execute();
    }
}
?>