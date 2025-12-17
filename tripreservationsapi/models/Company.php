<?php
class Company {
    private $conn;
    private $table = "companies";

    public $id;
    public $user_id;
    public $company_name;
    public $rc_number;
    public $tax_id;
    public $phone;
    public $address;
    public $email;
    public $website;
    public $logo_url;
    public $description;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function create() {
        $query = "INSERT INTO " . $this->table . " 
                  SET user_id = :user_id, 
                      company_name = :company_name, 
                      rc_number = :rc_number, 
                      tax_id = :tax_id, 
                      phone = :phone, 
                      address = :address, 
                      email = :email, 
                      website = :website, 
                      description = :description";
        
        $stmt = $this->conn->prepare($query);
        
        // Nettoyage des données
        $this->company_name = htmlspecialchars(strip_tags($this->company_name));
        $this->rc_number = htmlspecialchars(strip_tags($this->rc_number));
        $this->tax_id = htmlspecialchars(strip_tags($this->tax_id));
        $this->phone = htmlspecialchars(strip_tags($this->phone));
        $this->address = htmlspecialchars(strip_tags($this->address));
        $this->email = htmlspecialchars(strip_tags($this->email));
        $this->website = htmlspecialchars(strip_tags($this->website));
        $this->description = htmlspecialchars(strip_tags($this->description));
        
        $stmt->bindParam(":user_id", $this->user_id);
        $stmt->bindParam(":company_name", $this->company_name);
        $stmt->bindParam(":rc_number", $this->rc_number);
        $stmt->bindParam(":tax_id", $this->tax_id);
        $stmt->bindParam(":phone", $this->phone);
        $stmt->bindParam(":address", $this->address);
        $stmt->bindParam(":email", $this->email);
        $stmt->bindParam(":website", $this->website);
        $stmt->bindParam(":description", $this->description);
        
        return $stmt->execute();
    }
}
?>