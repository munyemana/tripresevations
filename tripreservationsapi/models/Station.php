<?php
class Station {
    private $conn;
    private $table_name = "stations";
    
    public function __construct($db) {
        $this->conn = $db;
    }
    
    // Récupérer toutes les stations avec les villes
    public function getAllWithCities() {
        $query = "SELECT s.*, c.name as city_name, c.region, c.country
                  FROM {$this->table_name} s
                  JOIN cities c ON s.city_id = c.id
                  ORDER BY c.name, s.name";
        
        try {
            $stmt = $this->conn->prepare($query);
            $stmt->execute();
            return $stmt->fetchAll(PDO::FETCH_ASSOC);
        } catch(PDOException $e) {
            error_log("Erreur récupération stations: " . $e->getMessage());
            return array();
        }
    }
    
    // Récupérer les stations d'une ville spécifique
    public function getByCityId($city_id) {
        $query = "SELECT s.*, c.name as city_name
                  FROM {$this->table_name} s
                  JOIN cities c ON s.city_id = c.id
                  WHERE s.city_id = :city_id
                  ORDER BY s.name";
        
        try {
            $stmt = $this->conn->prepare($query);
            $stmt->execute(array(":city_id" => $city_id));
            return $stmt->fetchAll(PDO::FETCH_ASSOC);
        } catch(PDOException $e) {
            error_log("Erreur récupération stations ville: " . $e->getMessage());
            return array();
        }
    }
}
?>