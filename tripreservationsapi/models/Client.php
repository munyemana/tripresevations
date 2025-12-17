<?php
class Client {
    private $conn;
    private $table = "clients";

    public $id;
    public $user_id;
    public $first_name;
    public $last_name;
    public $phone;
    public $cin;
    public $date_of_birth;
    public $address;

    public function __construct($db) {
        $this->conn = $db;
    }

public function create() {
    $query = "INSERT INTO " . $this->table . " 
              SET user_id = :user_id, 
                  first_name = :first_name, 
                  last_name = :last_name, 
                  phone = :phone, 
                  cin = :cin, 
                  date_of_birth = :date_of_birth, 
                  address = :address";
    
    $stmt = $this->conn->prepare($query);
    
    // Nettoyage des données avec vérification de null
    $this->first_name = htmlspecialchars(strip_tags($this->first_name));
    $this->last_name = htmlspecialchars(strip_tags($this->last_name));
    $this->phone = htmlspecialchars(strip_tags($this->phone));
    $this->cin = htmlspecialchars(strip_tags($this->cin));
    
    // Corriger le problème pour address qui peut être null
    if ($this->address !== null) {
        $this->address = htmlspecialchars(strip_tags($this->address));
    }
    
    // Gérer aussi date_of_birth qui peut être null
    if ($this->date_of_birth !== null) {
        // Si c'est une date, on ne devrait pas appliquer strip_tags
        // Juste la valider comme date
        $this->date_of_birth = $this->date_of_birth;
    }
    
    $stmt->bindParam(":user_id", $this->user_id);
    $stmt->bindParam(":first_name", $this->first_name);
    $stmt->bindParam(":last_name", $this->last_name);
    $stmt->bindParam(":phone", $this->phone);
    $stmt->bindParam(":cin", $this->cin);
    $stmt->bindParam(":date_of_birth", $this->date_of_birth);
    $stmt->bindParam(":address", $this->address);
    
    return $stmt->execute();
}
}
?>