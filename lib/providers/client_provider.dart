import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class ClientProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  Map<String, dynamic>? _userData;
  List<dynamic> _myReservations = [];
  List<dynamic> _notifications = [];
  int _unreadNotificationsCount = 0;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get userData => _userData;
  List<dynamic> get myReservations => _myReservations;
  List<dynamic> get notifications => _notifications;
  int get unreadNotificationsCount => _unreadNotificationsCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUserData() async {
    _userData = await _authService.getUserData();
    notifyListeners();
  }

  Future<List<dynamic>> getCities() async {
    try {
      final response = await _apiService.getCities();
      if (response['success']) {
        return response['cities'];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<dynamic>> getStations(int cityId) async {
    try {
      final response = await _apiService.getStations(cityId);
      if (response['success']) {
        return response['stations'];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> searchTrips({
    required int departureStationId,
    required int arrivalStationId,
    required String departureDate,
  }) async {
    try {
      return await _apiService.searchTrips(
        departureStationId: departureStationId,
        arrivalStationId: arrivalStationId,
        departureDate: departureDate,
      );
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
        'trips': [],
      };
    }
  }

  Future<Map<String, dynamic>> getTripDetails(int tripId) async {
    try {
      return await _apiService.getTripDetails(tripId);
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> getTripSeats(int tripId) async {
    try {
      return await _apiService.getTripSeats(tripId);
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
        'seats': [],
      };
    }
  }

  Future<Map<String, dynamic>> createReservation({
    required int tripId,
    required int seatId,
    required String paymentMethod,
    String? notes,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _authService.getToken();
      final response = await _apiService.createReservation(
        token!,
        tripId: tripId,
        seatId: seatId,
        paymentMethod: paymentMethod,
        notes: notes,
      );

      _isLoading = false;
      notifyListeners();

      return response;
    } catch (e) {
      _isLoading = false;
      notifyListeners();

      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  Future<void> loadMyReservations() async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _authService.getToken();
      final response = await _apiService.getMyReservations(token!);

      if (response['success']) {
        _myReservations = response['reservations'];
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

  Future<void> loadNotifications() async {
    try {
      final token = await _authService.getToken();
      final response = await _apiService.getNotifications(token!);

      if (response['success']) {
        _notifications = response['notifications'];
        _unreadNotificationsCount = response['unread_count'];
        notifyListeners();
      }
    } catch (e) {
      // Ignorer l'erreur
    }
  }

  Future<void> markNotificationAsRead(int notificationId) async {
    try {
      final token = await _authService.getToken();
      await _apiService.markNotificationAsRead(token!, notificationId);

      // Mettre à jour localement
      final index = _notifications.indexWhere((n) => n['id'] == notificationId);
      if (index != -1) {
        _notifications[index]['is_read'] = 1;
        _unreadNotificationsCount = _unreadNotificationsCount > 0
            ? _unreadNotificationsCount - 1
            : 0;
        notifyListeners();
      }
    } catch (e) {
      // Ignorer l'erreur
    }
  }

  Future<void> markAllNotificationsAsRead() async {
    try {
      final token = await _authService.getToken();
      await _apiService.markAllNotificationsAsRead(token!);

      // Mettre à jour localement
      for (var notification in _notifications) {
        notification['is_read'] = 1;
      }
      _unreadNotificationsCount = 0;
      notifyListeners();
    } catch (e) {
      // Ignorer l'erreur
    }
  }

  Future<void> cancelReservation(int reservationId) async {
    try {
      final token = await _authService.getToken();
      await _apiService.cancelReservation(token!, reservationId);

      // Recharger les réservations
      await loadMyReservations();
    } catch (e) {
      throw e.toString();
    }
  }
}