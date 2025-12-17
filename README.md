# tripresevations

A new Flutter project tripresevations.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# Tripresevations

Application mobile de réservation de voyages – Flutter + API PHP + MySQL

Projet réalisé dans le cadre du Master en Génie Logiciel
Université du Grand Lac de Bujumbura (UGL)

📌 Description du projet

TripReservations est une application mobile conçue pour faciliter la réservation de voyages (bus, minibus, taxi voyageur, etc.).

Elle permet de consulter les voyages disponibles, réserver des sièges, voir l’occupation en temps réel, et recevoir des alertes en cas d’événements importants tels que des retards, changements d’horaires ou annulations.

L’application comprend deux modules :

👤 Interface Client

🛠️ Interface Admin

Elle utilise une API REST écrite en PHP et une base de données MySQL.

🎯 Objectifs du projet

Améliorer la gestion des réservations

Réduire les erreurs humaines

Optimiser le remplissage de véhicules

Communiquer les retards en temps réel

Faciliter la supervision pour les administrateurs

Offrir une interface simple et moderne

👥 Les deux parties de l’application
🔹 1️⃣ Module Client

Le client peut :

s’inscrire et se connecter

consulter les voyages disponibles

visualiser les sièges libres dans un véhicule

réserver une place

annuler une réservation

recevoir des alertes sur retards, annulations, etc.

🔹 2️⃣ Module Admin

L’administrateur peut :

gérer les voyages

gérer les véhicules et leurs sièges

consulter les réservations

générer des alertes d’événements :

retards du véhicule

changement d’horaire

changement d’itinéraire

incident ou panne

assurer un suivi opérationnel

🚨 Gestion des alertes

Le système comprend un mécanisme de notification interne permettant au client et à l’administrateur d’être informés en temps réel :

Côté client :

véhicule en retard

départ modifié

voyage annulé

confirmation de réservation

rappel de départ

Côté admin :

notification de réservation

annulation de client

dépassement du seuil de sièges

retard déclaré par le conducteur

🧱 Architecture technique
Niveau	Technologie
Application mobile	Flutter
Backend / API	PHP
Base de données	MySQL
Échanges	JSON / HTTP REST
Hébergement local	XAMPP / Laragon
