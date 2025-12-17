<?php
class Reservation {
    private $conn;
    private $table = "reservations";

    public $id;
    public $client_id;
    public $trip_id;
    public $seat_id;
    public $reservation_code;
    public $status;
    public $payment_status;
    public $payment_method;
    public $total_amount;
    public $notes;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function create() {
        // Vérifier la disponibilité du siège
        if(!$this->isSeatAvailable()) {
            return array("error" => "Ce siège n'est pas disponible");
        }

        // Générer un code de réservation unique
        $this->reservation_code = $this->generateReservationCode();

        $query = "INSERT INTO " . $this->table . " 
                  SET client_id = :client_id,
                      trip_id = :trip_id,
                      seat_id = :seat_id,
                      reservation_code = :reservation_code,
                      status = :status,
                      payment_status = :payment_status,
                      payment_method = :payment_method,
                      total_amount = :total_amount,
                      notes = :notes";
        
        $stmt = $this->conn->prepare($query);
        
        $stmt->bindParam(":client_id", $this->client_id);
        $stmt->bindParam(":trip_id", $this->trip_id);
        $stmt->bindParam(":seat_id", $this->seat_id);
        $stmt->bindParam(":reservation_code", $this->reservation_code);
        $stmt->bindParam(":status", $this->status);
        $stmt->bindParam(":payment_status", $this->payment_status);
        $stmt->bindParam(":payment_method", $this->payment_method);
        $stmt->bindParam(":total_amount", $this->total_amount);
        $stmt->bindParam(":notes", $this->notes);
        
        if($stmt->execute()) {
            // Mettre à jour les sièges disponibles
            $this->updateAvailableSeats();
            
            return array(
                "success" => true,
                "reservation_code" => $this->reservation_code,
                "reservation_id" => $this->conn->lastInsertId()
            );
        }
        
        return array("error" => "Impossible de créer la réservation");
    }

    private function isSeatAvailable() {
        $query = "SELECT r.id 
                  FROM reservations r
                  WHERE r.trip_id = ? 
                  AND r.seat_id = ? 
                  AND r.status IN ('confirmed', 'pending')";
        
        $stmt = $this->conn->prepare($query);
        $stmt->execute([$this->trip_id, $this->seat_id]);
        
        return $stmt->rowCount() == 0;
    }

    private function generateReservationCode() {
        return 'RES' . date('Ymd') . strtoupper(substr(md5(uniqid()), 0, 6));
    }

    private function updateAvailableSeats() {
        $query = "UPDATE trips 
                  SET available_seats = available_seats - 1 
                  WHERE id = ? AND available_seats > 0";
        
        $stmt = $this->conn->prepare($query);
        $stmt->execute([$this->trip_id]);
    }

    public function getTripReservations($trip_id, $company_id) {
        $query = "SELECT r.*, 
                         c.first_name, c.last_name, c.phone, c.email,
                         s.seat_number,
                         t.departure_time, t.estimated_arrival_time,
                         ds.name as departure_station,
                         as.name as arrival_station
                  FROM " . $this->table . " r
                  JOIN clients c ON r.client_id = c.id
                  JOIN seats s ON r.seat_id = s.id
                  JOIN trips t ON r.trip_id = t.id
                  JOIN stations ds ON t.departure_station_id = ds.id
                  JOIN stations as ON t.arrival_station_id = as.id
                  WHERE r.trip_id = ? 
                  AND t.company_id = ?
                  ORDER BY r.reservation_date DESC";
        
        $stmt = $this->conn->prepare($query);
        $stmt->execute([$trip_id, $company_id]);
        
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    public function getCompanyReservations($company_id, $filters = []) {
       $query = "SELECT r.*, 
                 c.first_name, c.last_name, c.phone,
                 s.seat_number,
                 t.departure_time, t.estimated_arrival_time, t.status as trip_status,
                 b.bus_number,
                 ds.name AS departure_station,
                 arr.name AS arrival_station
          FROM reservations r
          JOIN clients c ON r.client_id = c.id
          JOIN seats s ON r.seat_id = s.id
          JOIN trips t ON r.trip_id = t.id
          JOIN buses b ON t.bus_id = b.id
          JOIN stations ds ON t.departure_station_id = ds.id
          JOIN stations arr ON t.arrival_station_id = arr.id
          WHERE t.company_id = ?";
;
        
        $params = [$company_id];
        
        if(isset($filters['status']) && $filters['status'] != 'all') {
            $query .= " AND r.status = ?";
            $params[] = $filters['status'];
        }
        
        if(isset($filters['date_from']) && !empty($filters['date_from'])) {
            $query .= " AND DATE(t.departure_time) >= ?";
            $params[] = $filters['date_from'];
        }
        
        if(isset($filters['date_to']) && !empty($filters['date_to'])) {
            $query .= " AND DATE(t.departure_time) <= ?";
            $params[] = $filters['date_to'];
        }
        
        if(isset($filters['search']) && !empty($filters['search'])) {
            $query .= " AND (r.reservation_code LIKE ? OR c.first_name LIKE ? OR c.last_name LIKE ?)";
            $search = "%" . $filters['search'] . "%";
            $params[] = $search;
            $params[] = $search;
            $params[] = $search;
        }
        
        $query .= " ORDER BY r.reservation_date DESC";
        
        $stmt = $this->conn->prepare($query);
        $stmt->execute($params);
        
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    public function getReservationStats($company_id, $period = 'today') {
        $date_condition = "";
        switch($period) {
            case 'today':
                $date_condition = "AND DATE(r.reservation_date) = CURDATE()";
                break;
            case 'week':
                $date_condition = "AND r.reservation_date >= DATE_SUB(NOW(), INTERVAL 7 DAY)";
                break;
            case 'month':
                $date_condition = "AND r.reservation_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)";
                break;
        }
        
        $query = "SELECT 
                    COUNT(*) as total_reservations,
                    SUM(CASE WHEN r.status = 'confirmed' THEN 1 ELSE 0 END) as confirmed_reservations,
                    SUM(CASE WHEN r.status = 'pending' THEN 1 ELSE 0 END) as pending_reservations,
                    SUM(CASE WHEN r.status = 'cancelled' THEN 1 ELSE 0 END) as cancelled_reservations,
                    SUM(CASE WHEN r.status = 'completed' THEN 1 ELSE 0 END) as completed_reservations,
                    SUM(CASE WHEN r.payment_status = 'paid' THEN r.total_amount ELSE 0 END) as total_revenue,
                    AVG(r.total_amount) as average_ticket_price
                  FROM " . $this->table . " r
                  JOIN trips t ON r.trip_id = t.id
                  WHERE t.company_id = ? $date_condition";
        
        $stmt = $this->conn->prepare($query);
        $stmt->execute([$company_id]);
        
        return $stmt->fetch(PDO::FETCH_ASSOC);
    }

    public function updateStatus($reservation_id, $company_id, $status) {
        $query = "UPDATE " . $this->table . " r
                  JOIN trips t ON r.trip_id = t.id
                  SET r.status = ?
                  WHERE r.id = ? AND t.company_id = ?";
        
        $stmt = $this->conn->prepare($query);
        return $stmt->execute([$status, $reservation_id, $company_id]);
    }
  // Récupérer les statistiques des réservations
   

    // Mettre à jour le statut de paiement
    public function updatePaymentStatus($reservation_id, $company_id, $payment_status) {
        $query = "UPDATE {$this->table} r
                  JOIN trips t ON r.trip_id = t.id
                  SET r.payment_status = :payment_status
                  WHERE r.id = :id AND t.company_id = :company_id";
        
        try {
            $stmt = $this->conn->prepare($query);
            return $stmt->execute(array(
                ":id" => $reservation_id,
                ":company_id" => $company_id,
                ":payment_status" => $payment_status
            ));
        } catch(PDOException $e) {
            error_log("Erreur updatePaymentStatus: " . $e->getMessage());
            return false;
        }
    }

    // Libérer un siège lors d'annulation
    public function releaseSeat($reservation_id) {
        $query = "UPDATE seats s
                  JOIN reservations r ON s.id = r.seat_id
                  SET s.is_available = 1
                  WHERE r.id = :reservation_id";
        
        try {
            $stmt = $this->conn->prepare($query);
            return $stmt->execute(array(":reservation_id" => $reservation_id));
        } catch(PDOException $e) {
            error_log("Erreur releaseSeat: " . $e->getMessage());
            return false;
        }
    }

    // Notifier le client d'un changement de statut
    public function notifyClient($reservation_id, $new_status) {
        $status_messages = array(
            'confirmed' => 'Votre réservation a été confirmée',
            'cancelled' => 'Votre réservation a été annulée',
            'completed' => 'Votre voyage est terminé',
            'delayed' => 'Votre trajet est retardé'
        );
        
        $message = isset($status_messages[$new_status]) 
            ? $status_messages[$new_status] 
            : "Le statut de votre réservation a changé";
        
        $query = "INSERT INTO client_notifications 
                  (client_id, notification_type, title, message)
                  SELECT r.client_id, 'reservation_update', :title, :message
                  FROM reservations r
                  WHERE r.id = :reservation_id";
        
        try {
            $stmt = $this->conn->prepare($query);
            return $stmt->execute(array(
                ":reservation_id" => $reservation_id,
                ":title" => "Mise à jour réservation",
                ":message" => $message
            ));
        } catch(PDOException $e) {
            error_log("Erreur notifyClient: " . $e->getMessage());
            return false;
        }
    }

    // Envoyer un email au client
    public function sendEmail($reservation_id, $message, $company_id) {
        // Récupérer les infos de la réservation et du client
        $query = "SELECT 
                    u.email as client_email,
                    c.first_name,
                    c.last_name,
                    r.reservation_code
                  FROM reservations r
                  JOIN clients c ON r.client_id = c.id
                  JOIN users u ON c.user_id = u.id
                  JOIN trips t ON r.trip_id = t.id
                  WHERE r.id = :reservation_id AND t.company_id = :company_id";
        
        try {
            $stmt = $this->conn->prepare($query);
            $stmt->execute(array(
                ":reservation_id" => $reservation_id,
                ":company_id" => $company_id
            ));
            
            $reservation = $stmt->fetch(PDO::FETCH_ASSOC);
            
            if($reservation) {
                // Ici, vous implémenteriez l'envoi d'email réel
                // Pour l'exemple, on simule l'envoi
                $to = $reservation['client_email'];
                $subject = "Message concernant votre réservation {$reservation['reservation_code']}";
                $full_message = "Cher {$reservation['first_name']},\n\n{$message}";
                
                // Simuler l'envoi d'email
                // mail($to, $subject, $full_message);
                
                return true;
            }
            return false;
        } catch(PDOException $e) {
            error_log("Erreur sendEmail: " . $e->getMessage());
            return false;
        }
    }

    // Exporter les réservations
    public function exportReservations($reservations, $format = 'csv') {
        $filename = "reservations_" . date('Y-m-d_H-i-s') . "." . $format;
        $filepath = "../exports/" . $filename;
        
        if(!is_dir('../exports')) {
            mkdir('../exports', 0777, true);
        }
        
        if($format == 'csv') {
            return $this->exportToCSV($reservations, $filepath, $filename);
        } elseif($format == 'excel') {
            return $this->exportToExcel($reservations, $filepath, $filename);
        } elseif($format == 'pdf') {
            return $this->exportToPDF($reservations, $filepath, $filename);
        }
        
        return false;
    }
    
    private function exportToCSV($reservations, $filepath, $filename) {
        $fp = fopen($filepath, 'w');
        
        // En-têtes
        fputcsv($fp, array(
            'Code', 'Client', 'Téléphone', 'Trajet', 
            'Date départ', 'Siège', 'Montant', 
            'Statut', 'Paiement', 'Date réservation'
        ));
        
        // Données
        foreach($reservations as $reservation) {
            fputcsv($fp, array(
                $reservation['reservation_code'],
                $reservation['first_name'] . ' ' . $reservation['last_name'],
                $reservation['phone'],
                $reservation['departure_station'] . ' → ' . $reservation['arrival_station'],
                $reservation['departure_time'],
                $reservation['seat_number'],
                $reservation['total_amount'] . ' MAD',
                $reservation['status'],
                $reservation['payment_status'],
                $reservation['reservation_date']
            ));
        }
        
        fclose($fp);
        
        // Retourner l'URL du fichier
        return "http://votre-domaine.com/exports/" . $filename;
    }
    
    private function exportToExcel($reservations, $filepath, $filename) {
        // Utiliser une bibliothèque comme PhpSpreadsheet
        // Pour l'exemple, créer un CSV avec extension .xls
        return $this->exportToCSV($reservations, str_replace('.xls', '.csv', $filepath), $filename);
    }
    
    private function exportToPDF($reservations, $filepath, $filename) {
        // Utiliser une bibliothèque comme TCPDF ou Dompdf
        // Pour l'exemple, créer un simple PDF
        $content = "<h1>Export des réservations</h1>";
        $content .= "<table border='1'><tr>";
        $content .= "<th>Code</th><th>Client</th><th>Trajet</th><th>Date</th><th>Montant</th></tr>";
        
        foreach($reservations as $reservation) {
            $content .= "<tr>";
            $content .= "<td>{$reservation['reservation_code']}</td>";
            $content .= "<td>{$reservation['first_name']} {$reservation['last_name']}</td>";
            $content .= "<td>{$reservation['departure_station']} → {$reservation['arrival_station']}</td>";
            $content .= "<td>{$reservation['departure_time']}</td>";
            $content .= "<td>{$reservation['total_amount']} MAD</td>";
            $content .= "</tr>";
        }
        
        $content .= "</table>";
        
        file_put_contents($filepath, $content);
        
        return "http://votre-domaine.com/exports/" . $filename;
    }

    // Supprimer une réservation
    public function deleteReservation($reservation_id, $company_id) {
        // D'abord libérer le siège
        $this->releaseSeat($reservation_id);
        
        $query = "DELETE r FROM {$this->table} r
                  JOIN trips t ON r.trip_id = t.id
                  WHERE r.id = :id AND t.company_id = :company_id";
        
        try {
            $stmt = $this->conn->prepare($query);
            return $stmt->execute(array(
                ":id" => $reservation_id,
                ":company_id" => $company_id
            ));
        } catch(PDOException $e) {
            error_log("Erreur deleteReservation: " . $e->getMessage());
            return false;
        }
    }
}