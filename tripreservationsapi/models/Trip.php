<?php
class Trip {
    private $conn;
    private $table_name = "trips";

    public $id;
    public $company_id;
    public $bus_id;
    public $departure_station_id;
    public $arrival_station_id;
    public $departure_time;
    public $estimated_arrival_time;
    public $actual_arrival_time;
    public $price;
    public $available_seats;
    public $status;
    public $delay_minutes;
    
    public function __construct($db) {
        $this->conn = $db;
    }

    // Méthode pour créer un trajet
    public function create() {
        try {
            // Vérifier si le bus est disponible pour cette période
            if(!$this->isBusAvailable($this->bus_id, $this->departure_time, $this->estimated_arrival_time)) {
                return array("error" => "Le bus n'est pas disponible pour cette période");
            }
            
            $query = "INSERT INTO {$this->table_name} 
                     (company_id, bus_id, departure_station_id, arrival_station_id, 
                      departure_time, estimated_arrival_time, price, available_seats, status)
                     VALUES (:company_id, :bus_id, :departure_station_id, :arrival_station_id,
                             :departure_time, :estimated_arrival_time, :price, :available_seats, :status)";
            
            $stmt = $this->conn->prepare($query);
            
            $stmt->execute(array(
                ":company_id" => $this->company_id,
                ":bus_id" => $this->bus_id,
                ":departure_station_id" => $this->departure_station_id,
                ":arrival_station_id" => $this->arrival_station_id,
                ":departure_time" => $this->departure_time,
                ":estimated_arrival_time" => $this->estimated_arrival_time,
                ":price" => $this->price,
                ":available_seats" => $this->available_seats,
                ":status" => $this->status
            ));
            
            $this->id = $this->conn->lastInsertId();
            
            return array("success" => true, "trip_id" => $this->id);
        } catch(PDOException $e) {
            error_log("Erreur création trajet: " . $e->getMessage());
            return array("error" => "Erreur lors de la création du trajet");
        }
    }
    
    // Vérifier si un bus est disponible
    private function isBusAvailable($bus_id, $departure_time, $arrival_time) {
        $query = "SELECT COUNT(*) as count 
                  FROM {$this->table_name} 
                  WHERE bus_id = :bus_id 
                  AND status NOT IN ('cancelled', 'completed')
                  AND (
                    (:departure_time BETWEEN departure_time AND estimated_arrival_time)
                    OR (:arrival_time BETWEEN departure_time AND estimated_arrival_time)
                    OR (departure_time BETWEEN :departure_time AND :arrival_time)
                  )";
        
        $stmt = $this->conn->prepare($query);
        $stmt->execute(array(
            ":bus_id" => $bus_id,
            ":departure_time" => $departure_time,
            ":arrival_time" => $arrival_time
        ));
        
        $result = $stmt->fetch(PDO::FETCH_ASSOC);
        return $result['count'] == 0;
    }
    
    // Créer les sièges pour un trajet
    public function createSeats($trip_id, $bus_id, $capacity) {
        try {
            // D'abord, récupérer les sièges du bus
            $query = "SELECT * FROM seats WHERE bus_id = :bus_id";
            $stmt = $this->conn->prepare($query);
            $stmt->execute(array(":bus_id" => $bus_id));
            $bus_seats = $stmt->fetchAll(PDO::FETCH_ASSOC);
            
            if(count($bus_seats) < $capacity) {
                // Créer les sièges manquants
                for($i = count($bus_seats) + 1; $i <= $capacity; $i++) {
                    $insert_query = "INSERT INTO seats (bus_id, seat_number, class, is_available) 
                                     VALUES (:bus_id, :seat_number, 'economy', 1)";
                    $insert_stmt = $this->conn->prepare($insert_query);
                    $insert_stmt->execute(array(
                        ":bus_id" => $bus_id,
                        ":seat_number" => $i
                    ));
                }
            }
            
            return true;
        } catch(PDOException $e) {
            error_log("Erreur création sièges: " . $e->getMessage());
            return false;
        }
    }
    
    // Récupérer les trajets d'une compagnie
    public function getCompanyTrips($company_id, $filters = array()) {
        $conditions = array("t.company_id = :company_id");
        $params = array(":company_id" => $company_id);
        
        // Appliquer les filtres
        if(!empty($filters['status']) && $filters['status'] != 'all') {
            $conditions[] = "t.status = :status";
            $params[':status'] = $filters['status'];
        }
        
        if(!empty($filters['date_from'])) {
            $conditions[] = "DATE(t.departure_time) >= :date_from";
            $params[':date_from'] = $filters['date_from'];
        }
        
        if(!empty($filters['date_to'])) {
            $conditions[] = "DATE(t.departure_time) <= :date_to";
            $params[':date_to'] = $filters['date_to'];
        }
        
        if(!empty($filters['search'])) {
            $search = "%{$filters['search']}%";
            $conditions[] = "(b.bus_number LIKE :search OR 
                            dep_station.name LIKE :search OR 
                            arr_station.name LIKE :search OR
                            dep_city.name LIKE :search OR
                            arr_city.name LIKE :search)";
            $params[':search'] = $search;
        }
        
        $where_clause = implode(" AND ", $conditions);
        
        $query = "SELECT 
                    t.*,
                    b.bus_number,
                    b.plate_number,
                    b.capacity,
                    b.brand,
                    b.model,
                    dep_station.name as departure_station,
                    dep_city.name as departure_city,
                    arr_station.name as arrival_station,
                    arr_city.name as arrival_city,
                    dep_station.address as departure_address,
                    arr_station.address as arrival_address,
                    (
                        SELECT COUNT(*) 
                        FROM reservations r 
                        WHERE r.trip_id = t.id 
                        AND r.status != 'cancelled'
                    ) as booked_seats,
                    (
                        SELECT COUNT(*)
                        FROM alerts a
                        WHERE a.trip_id = t.id
                        AND a.alert_type = 'delay'
                        AND a.status = 'sent'
                    ) as delay_alerts_count,
                    c.company_name
                  FROM {$this->table_name} t
                  JOIN buses b ON t.bus_id = b.id
                  JOIN stations dep_station ON t.departure_station_id = dep_station.id
                  JOIN cities dep_city ON dep_station.city_id = dep_city.id
                  JOIN stations arr_station ON t.arrival_station_id = arr_station.id
                  JOIN cities arr_city ON arr_station.city_id = arr_city.id
                  JOIN companies c ON t.company_id = c.id
                  WHERE {$where_clause}
                  ORDER BY t.departure_time ASC";
        
        try {
            $stmt = $this->conn->prepare($query);
            $stmt->execute($params);
            return $stmt->fetchAll(PDO::FETCH_ASSOC);
        } catch(PDOException $e) {
            error_log("Erreur récupération trajets: " . $e->getMessage());
            return array();
        }
    }
    
    // Mettre à jour le statut d'un trajet
    public function updateStatus($status) {
        $query = "UPDATE {$this->table_name} 
                  SET status = :status,
                      updated_at = NOW()
                  WHERE id = :id AND company_id = :company_id";
        
        try {
            $stmt = $this->conn->prepare($query);
            return $stmt->execute(array(
                ":id" => $this->id,
                ":company_id" => $this->company_id,
                ":status" => $status
            ));
        } catch(PDOException $e) {
            error_log("Erreur updateStatus: " . $e->getMessage());
            return false;
        }
    }
    
    // Mettre à jour le retard
    public function updateDelay() {
        $query = "UPDATE {$this->table_name} 
                  SET delay_minutes = :delay_minutes,
                      status = CASE WHEN :delay_minutes > 0 THEN 'delayed' ELSE status END,
                      updated_at = NOW()
                  WHERE id = :id AND company_id = :company_id";
        
        try {
            $stmt = $this->conn->prepare($query);
            return $stmt->execute(array(
                ":id" => $this->id,
                ":company_id" => $this->company_id,
                ":delay_minutes" => $this->delay_minutes
            ));
        } catch(PDOException $e) {
            error_log("Erreur updateDelay: " . $e->getMessage());
            return false;
        }
    }
    
    // Mettre à jour le trajet
    public function update() {
        $updates = array();
        $params = array(":id" => $this->id, ":company_id" => $this->company_id);
        
        if($this->departure_station_id !== null) {
            $updates[] = "departure_station_id = :departure_station_id";
            $params[':departure_station_id'] = $this->departure_station_id;
        }
        
        if($this->arrival_station_id !== null) {
            $updates[] = "arrival_station_id = :arrival_station_id";
            $params[':arrival_station_id'] = $this->arrival_station_id;
        }
        
        if($this->departure_time !== null) {
            $updates[] = "departure_time = :departure_time";
            $params[':departure_time'] = $this->departure_time;
        }
        
        if($this->estimated_arrival_time !== null) {
            $updates[] = "estimated_arrival_time = :estimated_arrival_time";
            $params[':estimated_arrival_time'] = $this->estimated_arrival_time;
        }
        
        if($this->price !== null) {
            $updates[] = "price = :price";
            $params[':price'] = $this->price;
        }
        
        if($this->status !== null) {
            $updates[] = "status = :status";
            $params[':status'] = $this->status;
        }
        
        if($this->actual_arrival_time !== null) {
            $updates[] = "actual_arrival_time = :actual_arrival_time";
            $params[':actual_arrival_time'] = $this->actual_arrival_time;
        }
        
        if($this->available_seats !== null) {
            $updates[] = "available_seats = :available_seats";
            $params[':available_seats'] = $this->available_seats;
        }
        
        if(empty($updates)) {
            return false;
        }
        
        $updates[] = "updated_at = NOW()";
        $updates_string = implode(", ", $updates);
        
        $query = "UPDATE {$this->table_name} 
                  SET {$updates_string}
                  WHERE id = :id AND company_id = :company_id";
        
        try {
            $stmt = $this->conn->prepare($query);
            return $stmt->execute($params);
        } catch(PDOException $e) {
            error_log("Erreur update trajet: " . $e->getMessage());
            return false;
        }
    }
    
    // Supprimer un trajet
    public function delete($trip_id, $company_id) {
        try {
            // Vérifier s'il y a des réservations actives
            $check_query = "SELECT COUNT(*) as reservation_count 
                           FROM reservations 
                           WHERE trip_id = :trip_id 
                           AND status NOT IN ('cancelled')";
            $check_stmt = $this->conn->prepare($check_query);
            $check_stmt->execute(array(":trip_id" => $trip_id));
            $result = $check_stmt->fetch(PDO::FETCH_ASSOC);
            
            if($result['reservation_count'] > 0) {
                return false; // Ne pas supprimer s'il y a des réservations actives
            }
            
            $query = "DELETE FROM {$this->table_name} 
                      WHERE id = :id AND company_id = :company_id";
            
            $stmt = $this->conn->prepare($query);
            return $stmt->execute(array(
                ":id" => $trip_id,
                ":company_id" => $company_id
            ));
        } catch(PDOException $e) {
            error_log("Erreur suppression trajet: " . $e->getMessage());
            return false;
        }
    }
    
    // Récupérer les statistiques des trajets
    public function getTripStats($company_id) {
        $query = "SELECT 
                    COUNT(*) as total_trips,
                    SUM(CASE WHEN status = 'scheduled' THEN 1 ELSE 0 END) as scheduled_count,
                    SUM(CASE WHEN status = 'boarding' THEN 1 ELSE 0 END) as boarding_count,
                    SUM(CASE WHEN status = 'departed' THEN 1 ELSE 0 END) as departed_count,
                    SUM(CASE WHEN status = 'arrived' THEN 1 ELSE 0 END) as arrived_count,
                    SUM(CASE WHEN status = 'delayed' THEN 1 ELSE 0 END) as delayed_count,
                    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) as cancelled_count,
                    AVG(price) as avg_price,
                    COALESCE(SUM(delay_minutes), 0) as total_delay_minutes,
                    COALESCE(SUM(CASE WHEN delay_minutes > 0 THEN 1 ELSE 0 END), 0) as delayed_trips_count,
                    (
                        SELECT COUNT(*)
                        FROM reservations r
                        JOIN trips t2 ON r.trip_id = t2.id
                        WHERE t2.company_id = :company_id
                        AND r.status = 'confirmed'
                        AND DATE(t2.departure_time) = CURDATE()
                    ) as today_reservations,
                    (
                        SELECT SUM(r.total_amount)
                        FROM reservations r
                        JOIN trips t2 ON r.trip_id = t2.id
                        WHERE t2.company_id = :company_id
                        AND r.status = 'confirmed'
                        AND r.payment_status = 'paid'
                        AND DATE(t2.departure_time) = CURDATE()
                    ) as today_revenue
                  FROM {$this->table_name}
                  WHERE company_id = :company_id
                  AND DATE(departure_time) >= CURDATE()";
        
        try {
            $stmt = $this->conn->prepare($query);
            $stmt->execute(array(":company_id" => $company_id));
            return $stmt->fetch(PDO::FETCH_ASSOC);
        } catch(PDOException $e) {
            error_log("Erreur statistiques trajets: " . $e->getMessage());
            return array();
        }
    }
    
    // Récupérer un trajet spécifique
    public function getById($trip_id, $company_id) {
        $query = "SELECT t.*, 
                         b.bus_number, b.plate_number, b.capacity,
                         dep_station.name as departure_station, dep_city.name as departure_city,
                         arr_station.name as arrival_station, arr_city.name as arrival_city
                  FROM {$this->table_name} t
                  JOIN buses b ON t.bus_id = b.id
                  JOIN stations dep_station ON t.departure_station_id = dep_station.id
                  JOIN cities dep_city ON dep_station.city_id = dep_city.id
                  JOIN stations arr_station ON t.arrival_station_id = arr_station.id
                  JOIN cities arr_city ON arr_station.city_id = arr_city.id
                  WHERE t.id = :trip_id AND t.company_id = :company_id";
        
        try {
            $stmt = $this->conn->prepare($query);
            $stmt->execute(array(
                ":trip_id" => $trip_id,
                ":company_id" => $company_id
            ));
            return $stmt->fetch(PDO::FETCH_ASSOC);
        } catch(PDOException $e) {
            error_log("Erreur getById: " . $e->getMessage());
            return null;
        }
    }
}
?>