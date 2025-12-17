import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2/tripreservationsapi/';

  // ============================================
  // MÉTHODES UTILITAIRES
  // ============================================

  Future<Map<String, dynamic>> _makeRequest({
    required String method,
    required String endpoint,
    String? token,
    Map<String, dynamic>? data,
    Map<String, String>? queryParams,
  }) async {
    try {
      final Uri uri = Uri.parse('$baseUrl$endpoint').replace(
        queryParameters: queryParams,
      );

      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      http.Response response;

      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(uri, headers: headers);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: data != null ? jsonEncode(data) : null,
          );
          break;
        case 'PUT':
          response = await http.put(
            uri,
            headers: headers,
            body: data != null ? jsonEncode(data) : null,
          );
          break;
        case 'DELETE':
          response = await http.delete(
            uri,
            headers: headers,
            body: data != null ? jsonEncode(data) : null,
          );
          break;
        default:
          throw Exception('Méthode HTTP non supportée: $method');
      }

      // Log pour débogage
      print('API Call: $method $endpoint');
      print('Status: ${response.statusCode}');
      print('Response: ${response.body}');

      return _handleResponse(response);
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'statusCode': response.statusCode,
          ...data,
        };
      } else {
        return {
          'success': false,
          'statusCode': response.statusCode,
          'message': data['message'] ?? 'Erreur inconnue',
          'error': data,
        };
      }
    } on FormatException catch (e) {
      print('JSON Parse Error: $e');
      return {
        'success': false,
        'statusCode': response.statusCode,
        'message': 'Erreur de format de réponse',
        'error': response.body,
      };
    }
  }

  // ============================================
  // AUTHENTIFICATION & INSCRIPTION
  // ============================================

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    return await _makeRequest(
      method: 'POST',
      endpoint: 'api/register.php',
      data: data,
    );
  }

  Future<Map<String, dynamic>> login(Map<String, dynamic> data) async {
    return await _makeRequest(
      method: 'POST',
      endpoint: 'api/login.php',
      data: data,
    );
  }

  // ============================================
  // ADMIN - DASHBOARD
  // ============================================

  Future<Map<String, dynamic>> getAdminDashboard(String token) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/dashboard_stats.php',
      token: token,
    );
  }

  // ============================================
  // ADMIN - BUS
  // ============================================

  Future<Map<String, dynamic>> getBuses(
      String token, {
        String status = 'all',
        String search = '',
      }) async {
    print(token);
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/buses.php',
      token: token,
      queryParams: {
        if (status != 'all') 'status': status,
        if (search.isNotEmpty) 'search': search,
      },
    );
  }

  Future<Map<String, dynamic>> createBus(
      String token,
      Map<String, dynamic> busData,
      ) async {
    print('sendingtoken:$token');
    return await _makeRequest(
      method: 'POST',
      endpoint: 'admin/buses.php',
      token: token,
      data: busData,
    );
  }

  Future<Map<String, dynamic>> updateBus(
      String token,
      Map<String, dynamic> busData,
      ) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'admin/buses.php',
      token: token,
      data: busData,
    );
  }

  Future<Map<String, dynamic>> deleteBus(
      String token,
      int busId,
      ) async {
    return await _makeRequest(
      method: 'DELETE',
      endpoint: 'admin/buses.php',
      token: token,
      data: {'id': busId},
    );
  }

  // ============================================
  // ADMIN - TRIPS (TRAJETS)
  // ============================================

  Future<Map<String, dynamic>> getTrips(
      String token, {
        String status = 'all',
        String dateFrom = '',
        String dateTo = '',
        String search = '',
      }) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/trips.php',
      token: token,
      queryParams: {
        if (status != 'all') 'status': status,
        if (dateFrom.isNotEmpty) 'date_from': dateFrom,
        if (dateTo.isNotEmpty) 'date_to': dateTo,
        if (search.isNotEmpty) 'search': search,
      },
    );
  }

  Future<Map<String, dynamic>> createTrip(
      String token,
      Map<String, dynamic> tripData,
      ) async {
    return await _makeRequest(
      method: 'POST',
      endpoint: 'admin/trips.php',
      token: token,
      data: tripData,
    );
  }

  Future<Map<String, dynamic>> updateTripStatus(
      String token,
      int tripId,
      String status, {
        String? alertMessage,
      }) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'admin/trips.php',
      token: token,
      data: {
        'id': tripId,
        'status': status,
        if (alertMessage != null) 'alert_message': alertMessage,
      },
    );
  }

  Future<Map<String, dynamic>> updateTripDelay(
      String token,
      int tripId,
      int delayMinutes,
      String delayReason,
      ) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'admin/trips.php',
      token: token,
      data: {
        'id': tripId,
        'delay_minutes': delayMinutes,
        'delay_reason': delayReason,
      },
    );
  }

  Future<Map<String, dynamic>> updateTrip(
      String token,
      int tripId,
      Map<String, dynamic> updates,
      ) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'admin/trips.php',
      token: token,
      data: {
        'id': tripId,
        ...updates,
      },
    );
  }

  Future<Map<String, dynamic>> deleteTrip(
      String token,
      int tripId,
      ) async {
    return await _makeRequest(
      method: 'DELETE',
      endpoint: 'admin/trips.php',
      token: token,
      data: {'id': tripId},
    );
  }

  Future<Map<String, dynamic>> getTripStats(String token) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/trips.php',
      token: token,
      queryParams: {'stats': 'true'},
    );
  }

  Future<Map<String, dynamic>> getAvailableBuses(String token) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/trips.php',
      token: token,
      queryParams: {'resource': 'buses'},
    );
  }

  Future<Map<String, dynamic>> getAdminStations(String token) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/trips.php',
      token: token,
      queryParams: {'resource': 'stations'},
    );
  }

  // ============================================
  // ADMIN - RESERVATIONS
  // ============================================

  Future<Map<String, dynamic>> getReservations(
      String token, {
        String status = 'all',
        String paymentStatus = 'all',
        String dateFrom = '',
        String dateTo = '',
        String search = '',
        int? tripId,
      }) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/reservations.php',
      token: token,
      queryParams: {
        if (status != 'all') 'status': status,
        if (paymentStatus != 'all') 'payment_status': paymentStatus,
        if (dateFrom.isNotEmpty) 'date_from': dateFrom,
        if (dateTo.isNotEmpty) 'date_to': dateTo,
        if (search.isNotEmpty) 'search': search,
        if (tripId != null) 'trip_id': tripId.toString(),
      },
    );
  }

  Future<Map<String, dynamic>> updateReservationStatus(
      String token,
      int reservationId,
      String status,
      ) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'admin/reservations.php',
      token: token,
      data: {
        'id': reservationId,
        'status': status,
      },
    );
  }

  Future<Map<String, dynamic>> updatePaymentStatus(
      String token,
      int reservationId,
      String paymentStatus,
      ) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'admin/reservations.php',
      token: token,
      data: {
        'id': reservationId,
        'payment_status': paymentStatus,
      },
    );
  }

  Future<Map<String, dynamic>> exportReservations(
      String token,
      String format, {
        Map<String, dynamic>? filters,
      }) async {
    return await _makeRequest(
      method: 'POST',
      endpoint: 'admin/reservations.php',
      token: token,
      queryParams: {'export': format},
      data: {'filters': filters ?? {}},
    );
  }

  Future<Map<String, dynamic>> sendReservationEmail(
      String token,
      int reservationId,
      String message,
      ) async {
    return await _makeRequest(
      method: 'POST',
      endpoint: 'admin/reservations.php',
      token: token,
      data: {
        'reservation_id': reservationId,
        'message': message,
      },
    );
  }

  Future<Map<String, dynamic>> deleteReservation(
      String token,
      int reservationId,
      ) async {
    return await _makeRequest(
      method: 'DELETE',
      endpoint: 'admin/reservations.php',
      token: token,
      data: {'id': reservationId},
    );
  }

  Future<Map<String, dynamic>> printTicket(
      String token,
      int reservationId,
      ) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/reservations.php',
      token: token,
      queryParams: {
        'ticket': 'true',
        'reservation_id': reservationId.toString(),
      },
    );
  }

  Future<Map<String, dynamic>> getReservationStats(
      String token, {
        String? status,
        String? paymentStatus,
        String? dateFrom,
        String? dateTo,
        String? search,
        int? tripId,
      }) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/reservations.php',
      token: token,
      queryParams: {
        'stats': 'true',
        if (status != null && status != 'all') 'status': status,
        if (paymentStatus != null && paymentStatus != 'all')
          'payment_status': paymentStatus,
        if (dateFrom != null) 'date_from': dateFrom,
        if (dateTo != null) 'date_to': dateTo,
        if (search != null) 'search': search,
        if (tripId != null) 'trip_id': tripId.toString(),
      },
    );
  }

  // ============================================
  // ADMIN - ALERTS
  // ============================================

  Future<Map<String, dynamic>> getAlerts(
      String token, {
        String status = 'all',
        String type = 'all',
        String dateFrom = '',
        String dateTo = '',
      }) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/alerts.php',
      token: token,
      queryParams: {
        if (status != 'all') 'status': status,
        if (type != 'all') 'type': type,
        if (dateFrom.isNotEmpty) 'date_from': dateFrom,
        if (dateTo.isNotEmpty) 'date_to': dateTo,
      },
    );
  }

  Future<Map<String, dynamic>> createAlert(
      String token,
      Map<String, dynamic> alertData,
      ) async {
    return await _makeRequest(
      method: 'POST',
      endpoint: 'admin/alerts.php',
      token: token,
      data: alertData,
    );
  }

  Future<Map<String, dynamic>> updateAlert(
      String token,
      int alertId,
      Map<String, dynamic> updates,
      ) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'admin/alerts.php',
      token: token,
      data: {
        'id': alertId,
        ...updates,
      },
    );
  }

  Future<Map<String, dynamic>> deleteAlert(
      String token,
      int alertId,
      ) async {
    return await _makeRequest(
      method: 'DELETE',
      endpoint: 'admin/alerts.php',
      token: token,
      data: {'id': alertId},
    );
  }

  // ============================================
  // CLIENT - VILLES & STATIONS
  // ============================================

  Future<Map<String, dynamic>> getCities() async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'client/cities.php',
    );
  }

  Future<Map<String, dynamic>> getStations(int cityId) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'client/stations.php',
      queryParams: {'city_id': cityId.toString()},
    );
  }

  Future<Map<String, dynamic>> getAllStations() async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'client/all_stations.php',
    );
  }

  // ============================================
  // CLIENT - RECHERCHE DE TRAJETS
  // ============================================

  Future<Map<String, dynamic>> searchTrips({
    required int departureStationId,
    required int arrivalStationId,
    required String departureDate,
  }) async {
    return await _makeRequest(
      method: 'POST',
      endpoint: 'client/search_trips.php',
      data: {
        'departure_station_id': departureStationId,
        'arrival_station_id': arrivalStationId,
        'departure_date': departureDate,
      },
    );
  }

  Future<Map<String, dynamic>> getTripDetails(int tripId) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'client/trip_details.php',
      queryParams: {'trip_id': tripId.toString()},
    );
  }

  Future<Map<String, dynamic>> getTripSeats(int tripId) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'client/trip_seats.php',
      queryParams: {'trip_id': tripId.toString()},
    );
  }

  // ============================================
  // CLIENT - RÉSERVATIONS
  // ============================================

  Future<Map<String, dynamic>> createReservation(
      String token, {
        required int tripId,
        required int seatId,
        required String paymentMethod,
        String? notes,
      }) async {
    return await _makeRequest(
      method: 'POST',
      endpoint: 'client/create_reservation.php',
      token: token,
      data: {
        'trip_id': tripId,
        'seat_id': seatId,
        'payment_method': paymentMethod,
        'notes': notes,
        'status': 'confirmed',
        'payment_status': paymentMethod == 'cash' ? 'pending' : 'paid',
      },
    );
  }

  Future<Map<String, dynamic>> getMyReservations(String token) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'client/my_reservations.php',
      token: token,
    );
  }

  Future<Map<String, dynamic>> cancelReservation(
      String token,
      int reservationId,
      ) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'client/cancel_reservation.php',
      token: token,
      data: {'reservation_id': reservationId},
    );
  }

  Future<Map<String, dynamic>> getReservationDetails(
      String token,
      int reservationId,
      ) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'client/reservation_details.php',
      token: token,
      queryParams: {'reservation_id': reservationId.toString()},
    );
  }

  // ============================================
  // CLIENT - NOTIFICATIONS
  // ============================================

  Future<Map<String, dynamic>> getNotifications(String token) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'client/notifications.php',
      token: token,
    );
  }

  Future<Map<String, dynamic>> markNotificationAsRead(
      String token,
      int notificationId,
      ) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'client/notifications.php',
      token: token,
      data: {
        'notification_id': notificationId,
        'is_read': 1,
      },
    );
  }

  Future<Map<String, dynamic>> markAllNotificationsAsRead(
      String token,
      ) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'client/notifications.php',
      token: token,
      data: {'mark_all_as_read': true},
    );
  }

  Future<Map<String, dynamic>> getUnreadNotificationsCount(String token) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'client/notifications_count.php',
      token: token,
    );
  }

  // ============================================
  // CLIENT - PROFIL
  // ============================================

  Future<Map<String, dynamic>> getProfile(String token) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'client/profile.php',
      token: token,
    );
  }

  Future<Map<String, dynamic>> updateProfile(
      String token,
      Map<String, dynamic> profileData,
      ) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'client/profile.php',
      token: token,
      data: profileData,
    );
  }

  Future<Map<String, dynamic>> changePassword(
      String token, {
        required String currentPassword,
        required String newPassword,
      }) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: 'client/change_password.php',
      token: token,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }

  // ============================================
  // UTILITAIRES SUPPLÉMENTAIRES
  // ============================================

  Future<Map<String, dynamic>> getCompanyInfo(String token) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/company_info.php',
      token: token,
    );
  }

  Future<Map<String, dynamic>> getStatistics(
      String token, {
        String period = 'month',
      }) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/statistics.php',
      token: token,
      queryParams: {'period': period},
    );
  }

  Future<Map<String, dynamic>> getRevenueReport(
      String token, {
        String startDate = '',
        String endDate = '',
      }) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: 'admin/revenue_report.php',
      token: token,
      queryParams: {
        if (startDate.isNotEmpty) 'start_date': startDate,
        if (endDate.isNotEmpty) 'end_date': endDate,
      },
    );
  }

  // ============================================
  // METHODES SHORTCUT (pour la compatibilité)
  // ============================================

  Future<Map<String, dynamic>> get(String endpoint,
      {String? token, Map<String, String>? queryParameters}) async {
    return await _makeRequest(
      method: 'GET',
      endpoint: endpoint,
      token: token,
      queryParams: queryParameters,
    );
  }

  Future<Map<String, dynamic>> post(String endpoint,
      {String? token, Map<String, dynamic>? data}) async {
    return await _makeRequest(
      method: 'POST',
      endpoint: endpoint,
      token: token,
      data: data,
    );
  }

  Future<Map<String, dynamic>> put(String endpoint,
      {String? token, Map<String, dynamic>? data}) async {
    return await _makeRequest(
      method: 'PUT',
      endpoint: endpoint,
      token: token,
      data: data,
    );
  }

  Future<Map<String, dynamic>> delete(String endpoint,
      {String? token, Map<String, dynamic>? data}) async {
    return await _makeRequest(
      method: 'DELETE',
      endpoint: endpoint,
      token: token,
      data: data,
    );
  }
}