<?php
class Alert {
    private $conn;
    private $table = "alerts";

    public $id;
    public $company_id;
    public $trip_id;
    public $alert_type;
    public $title;
    public $message;
    public $severity;
    public $scheduled_time;
    public $sent_time;
    public $status;
    public $recipients;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function create() {
        $query = "INSERT INTO " . $this->table . " 
                  SET company_id = :company_id,
                      trip_id = :trip_id,
                      alert_type = :alert_type,
                      title = :title,
                      message = :message,
                      severity = :severity,
                      scheduled_time = :scheduled_time,
                      recipients = :recipients,
                      status = :status";
        
        $stmt = $this->conn->prepare($query);
        
        $stmt->bindParam(":company_id", $this->company_id);
        $stmt->bindParam(":trip_id", $this->trip_id);
        $stmt->bindParam(":alert_type", $this->alert_type);
        $stmt->bindParam(":title", $this->title);
        $stmt->bindParam(":message", $this->message);
        $stmt->bindParam(":severity", $this->severity);
        $stmt->bindParam(":scheduled_time", $this->scheduled_time);
        $stmt->bindParam(":recipients", $this->recipients);
        $stmt->bindParam(":status", $this->status);
        
        if($stmt->execute()) {
            // Si l'alerte doit être envoyée immédiatement
            if($this->status == 'sent' || $this->scheduled_time == null) {
                $this->id = $this->conn->lastInsertId();
                $this->sendToClients();
            }
            return true;
        }
        return false;
    }

    private function sendToClients() {
        // Récupérer les clients concernés
        $clients = $this->getRecipientClients();
        
        foreach($clients as $client) {
            // Créer une notification pour chaque client
            $this->createClientNotification($client['id']);
            
            // Ici, vous pourriez intégrer:
            // 1. Notifications push (Firebase)
            // 2. SMS (API tierce)
            // 3. Email
            // Pour cet exemple, nous créons juste l'entrée en base
        }
        
        // Mettre à jour le statut de l'alerte
        $query = "UPDATE " . $this->table . " 
                  SET sent_time = NOW(), 
                      status = 'sent' 
                  WHERE id = ?";
        $stmt = $this->conn->prepare($query);
        $stmt->execute([$this->id]);
    }

    private function getRecipientClients() {
        if($this->recipients == 'all') {
            // Tous les clients qui ont réservé sur ce trajet
            $query = "SELECT DISTINCT c.id, c.user_id
                      FROM reservations r
                      JOIN clients c ON r.client_id = c.id
                      WHERE r.trip_id = ? AND r.status = 'confirmed'";
            $stmt = $this->conn->prepare($query);
            $stmt->execute([$this->trip_id]);
        } else {
            // Clients spécifiques
            $client_ids = json_decode($this->recipients, true);
            $placeholders = str_repeat('?,', count($client_ids) - 1) . '?';
            $query = "SELECT id, user_id FROM clients WHERE id IN ($placeholders)";
            $stmt = $this->conn->prepare($query);
            $stmt->execute($client_ids);
        }
        
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    private function createClientNotification($client_id) {
        $query = "INSERT INTO client_notifications 
                  (client_id, alert_id, title, message, notification_type)
                  VALUES (?, ?, ?, ?, ?)";
        
        $stmt = $this->conn->prepare($query);
        $stmt->execute([
            $client_id,
            $this->id,
            $this->title,
            $this->message,
            $this->alert_type
        ]);
    }

    public function getCompanyAlerts($company_id, $filters = []) {
        $query = "SELECT a.*, 
                         t.departure_time,
                         ds.name as departure_station,
                         as.name as arrival_station
                  FROM " . $this->table . " a
                  LEFT JOIN trips t ON a.trip_id = t.id
                  LEFT JOIN stations ds ON t.departure_station_id = ds.id
                  LEFT JOIN stations as ON t.arrival_station_id = as.id
                  WHERE a.company_id = ?";
        
        $params = [$company_id];
        
        if(isset($filters['status']) && $filters['status'] != 'all') {
            $query .= " AND a.status = ?";
            $params[] = $filters['status'];
        }
        
        if(isset($filters['type']) && $filters['type'] != 'all') {
            $query .= " AND a.alert_type = ?";
            $params[] = $filters['type'];
        }
        
        if(isset($filters['date_from']) && !empty($filters['date_from'])) {
            $query .= " AND DATE(a.scheduled_time) >= ?";
            $params[] = $filters['date_from'];
        }
        
        if(isset($filters['date_to']) && !empty($filters['date_to'])) {
            $query .= " AND DATE(a.scheduled_time) <= ?";
            $params[] = $filters['date_to'];
        }
        
        $query .= " ORDER BY a.scheduled_time DESC";
        
        $stmt = $this->conn->prepare($query);
        $stmt->execute($params);
        
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    public function createDelayAlert($company_id, $trip_id, $delay_minutes, $reason = '') {
        $this->company_id = $company_id;
        $this->trip_id = $trip_id;
        $this->alert_type = 'delay';
        $this->severity = $delay_minutes > 30 ? 'warning' : 'info';
        $this->title = "Retard du trajet";
        $this->message = "Votre trajet est retardé de $delay_minutes minutes. " . $reason;
        $this->recipients = 'all';
        $this->status = 'sent';
        $this->scheduled_time = date('Y-m-d H:i:s');
        
        return $this->create();
    }
}
?>