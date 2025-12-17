<?php
// middleware/auth_middleware.php

// Inclure d'abord la classe Session
include_once '../models/Session.php';

class AuthMiddleware {
    private $db;
    private $session;
    
    public function __construct($db) {
        $this->db = $db;
        $this->session = new Session($db);
    }
    
    public function authenticate($token) {
        if (empty($token)) {
            return array(
                "authenticated" => false,
                "message" => "Token d'authentification manquant"
            );
        }
        
        $validation = $this->session->validateToken($token);
        
        if (!$validation['valid']) {
            return array(
                "authenticated" => false,
                "message" => "Session invalide ou expirée"
            );
        }
        
        return array(
            "authenticated" => true,
            "user_id" => $validation['user_id'],
            "role" => $validation['role']
        );
    }
    
    public function requireRole($token, $requiredRole) {
        $auth = $this->authenticate($token);
        
        if (!$auth['authenticated']) {
            return $auth;
        }
        
        if ($auth['role'] !== $requiredRole) {
            return array(
                "authenticated" => false,
                "message" => "Accès non autorisé pour ce rôle"
            );
        }
        
        return $auth;
    }
    
    public function requireAnyRole($token, $allowedRoles) {
        $auth = $this->authenticate($token);
        
        if (!$auth['authenticated']) {
            return $auth;
        }
        
        if (!in_array($auth['role'], $allowedRoles)) {
            return array(
                "authenticated" => false,
                "message" => "Accès non autorisé"
            );
        }
        
        return $auth;
    }
}
?>