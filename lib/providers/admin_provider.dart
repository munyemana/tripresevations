import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AdminProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  Map<String, dynamic> _dashboardStats = {};
  List<dynamic> _todayTrips = [];
  List<dynamic> _recentReservations = [];
  List<dynamic> _buses = [];
  List<dynamic> _trips = [];
  List<dynamic> _reservations = [];
  List<dynamic> _alerts = [];
  List<dynamic> _stations = [];
  List<dynamic> _cities = [];
  Map<String, dynamic> _tripStats = {};
  Map<String, dynamic> _reservationStats = {};

  bool _isLoading = false;
  String? _error;

  // Getters
  Map<String, dynamic> get dashboardStats => _dashboardStats;
  List<dynamic> get todayTrips => _todayTrips;
  List<dynamic> get recentReservations => _recentReservations;
  List<dynamic> get buses => _buses;
  List<dynamic> get trips => _trips;
  List<dynamic> get reservations => _reservations;
  List<dynamic> get alerts => _alerts;
  List<dynamic> get stations => _stations;
  List<dynamic> get cities => _cities;
  Map<String, dynamic> get tripStats => _tripStats;
  Map<String, dynamic> get reservationStats => _reservationStats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ============================================
  // DASHBOARD
  // ============================================

  Future<void> loadDashboardStats() async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _authService.getToken();
      final response = await _apiService.getAdminDashboard(token!);

      if (response['success']) {
        _dashboardStats = response['stats'];
        _todayTrips = response['today_trips'] ?? [];
        _recentReservations = response['recent_reservations'] ?? [];
        _error = null;
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================
  // BUS
  // ============================================

  Future<void> loadBuses({String status = 'all', String search = ''}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _authService.getToken();
      final response = await _apiService.getBuses(
        token!,
        status: status,
        search: search,
      );

      if (response['success']) {
        _buses = response['buses'] ?? [];
        _error = null;
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> createBus(Map<String, dynamic> busData) async {
    try {
      final token = await _authService.getToken();
      print(token);
      final response = await _apiService.createBus(token!, busData);

      if (response['success']) {
        await loadBuses();
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updateBus(Map<String, dynamic> busData) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.updateBus(token!, busData);

      if (response['success']) {
        await loadBuses();
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> deleteBus(int busId) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.deleteBus(token!, busId);

      if (response['success']) {
        _buses.removeWhere((bus) => bus['id'] == busId);
        notifyListeners();
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // ============================================
  // TRIPS (TRAJETS)
  // ============================================

  Future<void> loadTrips({
    String status = 'all',
    String dateFrom = '',
    String dateTo = '',
    String search = '',
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _authService.getToken();
      final response = await _apiService.getTrips(
        token!,
        status: status,
        dateFrom: dateFrom,
        dateTo: dateTo,
        search: search,
      );

      if (response['success']) {
        _trips = response['trips'] ?? [];
        _error = null;
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> createTrip(Map<String, dynamic> tripData) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.createTrip(token!, tripData);

      if (response['success']) {
        await loadTrips();
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updateTripStatus(
      int tripId,
      String status, {
        String? alertMessage,
      }) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.updateTripStatus(
        token!,
        tripId,
        status,
        alertMessage: alertMessage,
      );

      if (response['success']) {
        // Mettre à jour localement
        final index = _trips.indexWhere((t) => t['id'] == tripId);
        if (index != -1) {
          _trips[index]['status'] = status;
          notifyListeners();
        }
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updateTripDelay(
      int tripId,
      int delayMinutes,
      String delayReason,
      ) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.updateTripDelay(
        token!,
        tripId,
        delayMinutes,
        delayReason,
      );

      if (response['success']) {
        // Mettre à jour localement
        final index = _trips.indexWhere((t) => t['id'] == tripId);
        if (index != -1) {
          _trips[index]['delay_minutes'] = delayMinutes;
          if (delayMinutes > 0) {
            _trips[index]['status'] = 'delayed';
          }
          notifyListeners();
        }
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updateTrip(
      int tripId,
      Map<String, dynamic> updates,
      ) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.updateTrip(
        token!,
        tripId,
        updates,
      );

      if (response['success']) {
        // Mettre à jour localement
        final index = _trips.indexWhere((t) => t['id'] == tripId);
        if (index != -1) {
          _trips[index] = {..._trips[index], ...updates};
          notifyListeners();
        }
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> deleteTrip(int tripId) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.deleteTrip(token!, tripId);

      if (response['success']) {
        _trips.removeWhere((t) => t['id'] == tripId);
        notifyListeners();
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getTripStats() async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.getTripStats(token!);

      if (response['success']) {
        _tripStats = response['stats'] ?? {};
        return {'success': true, 'stats': _tripStats};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<List<dynamic>> getAvailableBuses() async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.getAvailableBuses(token!);

      if (response['success']) {
        _buses = response['buses'] ?? [];
        return _buses;
      }
      return [];
    } catch (e) {
      print('Erreur lors du chargement des bus: $e');
      return [];
    }
  }

  Future<List<dynamic>> getStations() async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.getAdminStations(token!);

      if (response['success']) {
        _stations = response['stations'] ?? [];
        return _stations;
      }
      return [];
    } catch (e) {
      print('Erreur lors du chargement des stations: $e');
      return [];
    }
  }

  Future<List<dynamic>> getCities() async {
    try {
      final response = await _apiService.getCities();

      if (response['success']) {
        _cities = response['cities'] ?? [];
        return _cities;
      }
      return [];
    } catch (e) {
      print('Erreur lors du chargement des villes: $e');
      return [];
    }
  }

  /*Future<List<dynamic>> getTripReservations(int tripId) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.getTripReservations(token!, tripId);

      if (response['success']) {
        return response['reservations'] ?? [];
      }
      return [];
    } catch (e) {
      print('Erreur lors de la récupération des réservations: $e');
      return [];
    }
  }*/

  // ============================================
  // RESERVATIONS
  // ============================================

  Future<void> loadReservations({
    String status = 'all',
    String paymentStatus = 'all',
    String dateFrom = '',
    String dateTo = '',
    String search = '',
    int? tripId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _authService.getToken();
      final response = await _apiService.getReservations(
        token!,
        status: status,
        paymentStatus: paymentStatus,
        dateFrom: dateFrom,
        dateTo: dateTo,
        search: search,
        tripId: tripId,
      );

      if (response['success']) {
        _reservations = response['reservations'] ?? [];
        _reservationStats = response['stats'] ?? {};
        _error = null;
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> updateReservationStatus(
      int reservationId,
      String status,
      ) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.updateReservationStatus(
        token!,
        reservationId,
        status,
      );

      if (response['success']) {
        // Mettre à jour localement
        final index = _reservations.indexWhere((r) => r['id'] == reservationId);
        if (index != -1) {
          _reservations[index]['status'] = status;
          notifyListeners();
        }
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updatePaymentStatus(
      int reservationId,
      String paymentStatus,
      ) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.updatePaymentStatus(
        token!,
        reservationId,
        paymentStatus,
      );

      if (response['success']) {
        // Mettre à jour localement
        final index = _reservations.indexWhere((r) => r['id'] == reservationId);
        if (index != -1) {
          _reservations[index]['payment_status'] = paymentStatus;
          notifyListeners();
        }
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> exportReservations(
      String format, {
        String status = 'all',
        String paymentStatus = 'all',
        String dateFrom = '',
        String dateTo = '',
        String search = '',
      }) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.exportReservations(
        token!,
        format,
        filters: {
          if (status != 'all') 'status': status,
          if (paymentStatus != 'all') 'payment_status': paymentStatus,
          if (dateFrom.isNotEmpty) 'date_from': dateFrom,
          if (dateTo.isNotEmpty) 'date_to': dateTo,
          if (search.isNotEmpty) 'search': search,
        },
      );

      if (response['success']) {
        return {
          'success': true,
          'message': response['message'] ?? 'Export réussi',
          'file_url': response['file_url'],
        };
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> sendReservationEmail(
      int reservationId,
      String message,
      ) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.sendReservationEmail(
        token!,
        reservationId,
        message,
      );

      if (response['success']) {
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> deleteReservation(int reservationId) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.deleteReservation(
        token!,
        reservationId,
      );

      if (response['success']) {
        _reservations.removeWhere((r) => r['id'] == reservationId);
        notifyListeners();
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> printTicket(int reservationId) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.printTicket(
        token!,
        reservationId,
      );

      if (response['success']) {
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getReservationStats({
    String? status,
    String? paymentStatus,
    String? dateFrom,
    String? dateTo,
    String? search,
    int? tripId,
  }) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.getReservationStats(
        token!,
        status: status,
        paymentStatus: paymentStatus,
        dateFrom: dateFrom,
        dateTo: dateTo,
        search: search,
        tripId: tripId,
      );

      if (response['success']) {
        _reservationStats = response['stats'] ?? {};
        return {'success': true, 'stats': _reservationStats};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
/*
  Future<List<dynamic>> getClientHistory(int clientId) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.getClientHistory(
        token!,
        clientId,
      );

      if (response['success']) {
        return response['history'] ?? [];
      }
      return [];
    } catch (e) {
      print('Erreur lors de la récupération de l\'historique: $e');
      return [];
    }
  }
*/
  // ============================================
  // ALERTS
  // ============================================

  Future<void> loadAlerts({
    String status = 'all',
    String type = 'all',
    String dateFrom = '',
    String dateTo = '',
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _authService.getToken();
      final response = await _apiService.getAlerts(
        token!,
        status: status,
        type: type,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );

      if (response['success']) {
        _alerts = response['alerts'] ?? [];
        _error = null;
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> createAlert(Map<String, dynamic> alertData) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.createAlert(token!, alertData);

      if (response['success']) {
        await loadAlerts();
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updateAlert(
      int alertId,
      Map<String, dynamic> updates,
      ) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.updateAlert(
        token!,
        alertId,
        updates,
      );

      if (response['success']) {
        // Mettre à jour localement
        final index = _alerts.indexWhere((a) => a['id'] == alertId);
        if (index != -1) {
          _alerts[index] = {..._alerts[index], ...updates};
          notifyListeners();
        }
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> deleteAlert(int alertId) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.deleteAlert(token!, alertId);

      if (response['success']) {
        _alerts.removeWhere((a) => a['id'] == alertId);
        notifyListeners();
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /*Future<Map<String, dynamic>> createTripAlert(
      int tripId,
      Map<String, dynamic> alertData,
      ) async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.createTripAlert(
        token!,
        tripId,
        alertData,
      );

      if (response['success']) {
        await loadAlerts();
        return {'success': true, 'message': response['message']};
      } else {
        return {'success': false, 'message': response['message']};
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }*/

  // ============================================
  // UTILITAIRES
  // ============================================

  double calculateTotalRevenue() {
    double total = 0;
    for (final reservation in _reservations) {
      if (reservation['payment_status'] == 'paid') {
        total += (reservation['total_amount'] ?? 0).toDouble();
      }
    }
    return total;
  }

  int getReservationCountByStatus(String status) {
    if (status == 'all') return _reservations.length;
    return _reservations.where((r) => r['status'] == status).length;
  }

  int getReservationCountByPaymentStatus(String paymentStatus) {
    if (paymentStatus == 'all') return _reservations.length;
    return _reservations.where((r) => r['payment_status'] == paymentStatus).length;
  }

  double getAverageOccupancy() {
    if (_trips.isEmpty) return 0.0;

    double totalOccupancy = 0;
    for (final trip in _trips) {
      final bookedSeats = trip['booked_seats'] ?? 0;
      final capacity = trip['capacity'] ?? 1;
      totalOccupancy += (bookedSeats / capacity) * 100;
    }

    return totalOccupancy / _trips.length;
  }

  double getEstimatedRevenue() {
    double total = 0;
    for (final trip in _trips) {
      final bookedSeats = trip['booked_seats'] ?? 0;
      final price = trip['price'] ?? 0;
      total += bookedSeats * price;
    }
    return total;
  }

  Map<String, dynamic>? getTripById(int tripId) {
    try {
      return _trips.firstWhere((trip) => trip['id'] == tripId);
    } catch (e) {
      return null;
    }
  }

  List<dynamic> getTripsByDate(DateTime date) {
    return _trips.where((trip) {
      final tripDate = DateTime.parse(trip['departure_time']).toLocal();
      return tripDate.year == date.year &&
          tripDate.month == date.month &&
          tripDate.day == date.day;
    }).toList();
  }

  // ============================================
  // ERREURS & RESET
  // ============================================

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _dashboardStats = {};
    _todayTrips = [];
    _recentReservations = [];
    _buses = [];
    _trips = [];
    _reservations = [];
    _alerts = [];
    _stations = [];
    _cities = [];
    _tripStats = {};
    _reservationStats = {};
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}