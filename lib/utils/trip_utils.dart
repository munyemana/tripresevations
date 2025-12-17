import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/trip.dart';

class TripUtils {
  // Formater la durée
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0) {
      return '${hours}h${minutes.toString().padLeft(2, '0')}';
    } else {
      return '${minutes}min';
    }
  }

  // Formater la date
  static String formatDate(DateTime date, {bool withYear = false}) {
    final format = withYear ? DateFormat('dd/MM/yyyy') : DateFormat('dd/MM');
    return format.format(date);
  }

  // Formater l'heure
  static String formatTime(DateTime time) {
    return DateFormat('HH:mm').format(time);
  }

  // Formater la date et l'heure
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  // Formater le prix
  static String formatPrice(double price) {
    return '${price.toStringAsFixed(2)} MAD';
  }

  // Calculer le pourcentage d'occupation
  static double calculateOccupancyRate(int bookedSeats, int capacity) {
    if (capacity == 0) return 0;
    return (bookedSeats / capacity * 100);
  }

  // Obtenir le libellé du statut
  static String getStatusLabel(String status) {
    return TripStatus.toLabel(status);
  }

  // Obtenir la couleur du statut
  static Color getStatusColor(String status) {
    return TripStatus.toColor(status);
  }

  // Vérifier si un trajet est en retard
  static bool isTripDelayed(Trip trip) {
    if (trip.isDelayedStatus) return true;
    if (trip.delayMinutes > 0) return true;
    if (trip.estimatedArrivalWithDelay.isBefore(DateTime.now())) {
      return !trip.isArrived && !trip.isCancelled;
    }
    return false;
  }

  // Calculer le retard actuel
  static int calculateCurrentDelay(Trip trip) {
    if (trip.isArrived || trip.isCancelled) return 0;

    final now = DateTime.now();
    if (now.isAfter(trip.estimatedArrivalWithDelay)) {
      return now.difference(trip.estimatedArrivalWithDelay).inMinutes;
    }

    return trip.delayMinutes;
  }

  // Obtenir le statut d'affichage
  static String getDisplayStatus(Trip trip) {
    if (trip.isCancelled) return 'Annulé';

    if (isTripDelayed(trip)) {
      final currentDelay = calculateCurrentDelay(trip);
      if (currentDelay > 0) {
        return 'Retardé (+$currentDelay min)';
      }
      return 'Retardé';
    }

    return getStatusLabel(trip.status);
  }

  // Obtenir la couleur d'affichage
  static Color getDisplayColor(Trip trip) {
    if (trip.isCancelled) return Colors.grey;

    if (isTripDelayed(trip)) {
      final currentDelay = calculateCurrentDelay(trip);
      if (currentDelay > 30) return Colors.red;
      if (currentDelay > 15) return Colors.orange;
      return Colors.amber;
    }

    return getStatusColor(trip.status);
  }

  // Générer un résumé du trajet
  static String generateTripSummary(Trip trip) {
    return '${trip.departureStation?.name} → ${trip.arrivalStation?.name} • '
        '${formatDate(trip.departureTime)} ${formatTime(trip.departureTime)} • '
        '${trip.bus?.busNumber ?? "Bus"} • '
        '${trip.bookedSeats}/${trip.bus?.capacity ?? 0} places';
  }

  // Calculer le revenu potentiel
  static double calculatePotentialRevenue(Trip trip) {
    return trip.price * (trip.bus?.capacity ?? 0);
  }

  // Calculer le revenu actuel
  static double calculateCurrentRevenue(Trip trip) {
    return trip.price * trip.bookedSeats;
  }

  // Vérifier la disponibilité
  static bool checkAvailability(Trip trip, DateTime desiredDeparture, DateTime desiredArrival) {
    if (trip.departureTime.isAfter(desiredArrival) ||
        trip.estimatedArrivalTime.isBefore(desiredDeparture)) {
      return true;
    }
    return false;
  }

  // Générer des options de filtre de statut
  static List<Map<String, dynamic>> getStatusFilterOptions() {
    return [
      {'value': 'all', 'label': 'Tous les statuts', 'color': Colors.grey},
      ...TripStatus.values.map((status) => {
        'value': status.value,
        'label': status.label,
        'color': status.color,
      }).toList(),
    ];
  }

  // Générer des options de période
  static List<Map<String, dynamic>> getPeriodFilterOptions() {
    final now = DateTime.now();
    return [
      {'value': 'today', 'label': "Aujourd'hui", 'date': now},
      {'value': 'tomorrow', 'label': 'Demain', 'date': now.add(const Duration(days: 1))},
      {'value': 'week', 'label': '7 prochains jours', 'date': now.add(const Duration(days: 7))},
      {'value': 'month', 'label': '30 prochains jours', 'date': now.add(const Duration(days: 30))},
    ];
  }

  // Valider les dates de trajet
  static List<String> validateTripDates(
      DateTime departureTime,
      DateTime arrivalTime,
      {int? minDurationMinutes = 30, int? maxDurationHours = 24}
      ) {
    final errors = <String>[];

    if (departureTime.isBefore(DateTime.now())) {
      errors.add('La date de départ doit être dans le futur');
    }

    if (arrivalTime.isBefore(departureTime)) {
      errors.add('L\'heure d\'arrivée doit être après l\'heure de départ');
    }

    final duration = arrivalTime.difference(departureTime);

    if (minDurationMinutes != null && duration.inMinutes < minDurationMinutes) {
      errors.add('La durée minimale du trajet doit être de $minDurationMinutes minutes');
    }

    if (maxDurationHours != null && duration.inHours > maxDurationHours) {
      errors.add('La durée maximale du trajet doit être de $maxDurationHours heures');
    }

    return errors;
  }
}