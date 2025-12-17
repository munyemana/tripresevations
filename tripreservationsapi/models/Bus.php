<?php
class Bus {
    private $conn;
    private $table = "buses";

    public $id;
    public $company_id;
    public $bus_number;
    public $plate_number;
    public $brand;
    public $model;
    public $year;
    public $capacity;
    public $amenities;
    public $status;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function create() {
        $query = "INSERT INTO " . $this->table . " 
                  SET company_id = :company_id,
                      bus_number = :bus_number,
                      plate_number = :plate_number,
                      brand = :brand,
                      model = :model,
                      year = :year,
                      capacity = :capacity,
                      amenities = :amenities,
                      status = :status";
        
        $stmt = $this->conn->prepare($query);
        
        // Nettoyage
        $this->bus_number = htmlspecialchars(strip_tags($this->bus_number));
        $this->plate_number = htmlspecialchars(strip_tags($this->plate_number));
        $this->brand = htmlspecialchars(strip_tags($this->brand));
        $this->model = htmlspecialchars(strip_tags($this->model));
        $this->amenities = htmlspecialchars(strip_tags($this->amenities));
        
        $stmt->bindParam(":company_id", $this->company_id);
        $stmt->bindParam(":bus_number", $this->bus_number);
        $stmt->bindParam(":plate_number", $this->plate_number);
        $stmt->bindParam(":brand", $this->brand);
        $stmt->bindParam(":model", $this->model);
        $stmt->bindParam(":year", $this->year);
        $stmt->bindParam(":capacity", $this->capacity);
        $stmt->bindParam(":amenities", $this->amenities);
        $stmt->bindParam(":status", $this->status);
        
        if($stmt->execute()) {
            // Créer les sièges automatiquement
            $this->id = $this->conn->lastInsertId();
            $this->createSeats();
            return true;
        }
        return false;
    }

    private function createSeats() {
        for($i = 1; $i <= $this->capacity; $i++) {
            $query = "INSERT INTO seats (bus_id, seat_number) VALUES (?, ?)";
            $stmt = $this->conn->prepare($query);
            $stmt->execute([$this->id, $i]);
        }
    }

    public function update() {
        $query = "UPDATE " . $this->table . " 
                  SET bus_number = :bus_number,
                      plate_number = :plate_number,
                      brand = :brand,
                      model = :model,
                      year = :year,
                      capacity = :capacity,
                      amenities = :amenities,
                      status = :status
                  WHERE id = :id AND company_id = :company_id";
        
        $stmt = $this->conn->prepare($query);
        
        $stmt->bindParam(":id", $this->id);
        $stmt->bindParam(":company_id", $this->company_id);
        $stmt->bindParam(":bus_number", $this->bus_number);
        $stmt->bindParam(":plate_number", $this->plate_number);
        $stmt->bindParam(":brand", $this->brand);
        $stmt->bindParam(":model", $this->model);
        $stmt->bindParam(":year", $this->year);
        $stmt->bindParam(":capacity", $this->capacity);
        $stmt->bindParam(":amenities", $this->amenities);
        $stmt->bindParam(":status", $this->status);
        
        return $stmt->execute();
    }

    public function delete() {
        $query = "DELETE FROM " . $this->table . " 
                  WHERE id = ? AND company_id = ?";
        
        $stmt = $this->conn->prepare($query);
        return $stmt->execute([$this->id, $this->company_id]);
    }

    public function getCompanyBuses($company_id, $filters = []) {
        $query = "SELECT b.*, 
                         COUNT(DISTINCT t.id) as total_trips,
                         COUNT(DISTINCT r.id) as total_reservations
                  FROM " . $this->table . " b
                  LEFT JOIN trips t ON b.id = t.bus_id
                  LEFT JOIN reservations r ON t.id = r.trip_id
                  WHERE b.company_id = ?";
        
        $params = [$company_id];
        
        if(isset($filters['status']) && $filters['status'] != 'all') {
            $query .= " AND b.status = ?";
            $params[] = $filters['status'];
        }
        
        if(isset($filters['search']) && !empty($filters['search'])) {
            $query .= " AND (b.bus_number LIKE ? OR b.plate_number LIKE ? OR b.brand LIKE ?)";
            $search = "%" . $filters['search'] . "%";
            $params[] = $search;
            $params[] = $search;
            $params[] = $search;
        }
        
        $query .= " GROUP BY b.id ORDER BY b.created_at DESC";
        
        $stmt = $this->conn->prepare($query);
        $stmt->execute($params);
        
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    public function getBusStats($company_id) {
        $query = "SELECT 
                    COUNT(*) as total_buses,
                    SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_buses,
                    SUM(CASE WHEN status = 'maintenance' THEN 1 ELSE 0 END) as maintenance_buses,
                    SUM(CASE WHEN status = 'inactive' THEN 1 ELSE 0 END) as inactive_buses,
                    SUM(capacity) as total_capacity
                  FROM " . $this->table . " 
                  WHERE company_id = ?";
        
        $stmt = $this->conn->prepare($query);
        $stmt->execute([$company_id]);
        
        return $stmt->fetch(PDO::FETCH_ASSOC);
    }
}
?>