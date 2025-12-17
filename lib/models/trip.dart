import 'package:flutter/material.dart';

class Trip {
  int? id;
  int companyId;
  int busId;
  int departureStationId;
  int arrivalStationId;
  DateTime departureTime;
  DateTime estimatedArrivalTime;
  DateTime? actualArrivalTime;
  double price;
  int availableSeats;
  String status;
  int delayMinutes;
  DateTime createdAt;
  DateTime updatedAt;

  // Relations
  Bus? bus;
  Company? company;
  Station? departureStation;
  Station? arrivalStation;
  City? departureCity;
  City? arrivalCity;
  List<Seat>? seats;
  List<Reservation>? reservations;
  int bookedSeats;

  Trip({
    this.id,
    required this.companyId,
    required this.busId,
    required this.departureStationId,
    required this.arrivalStationId,
    required this.departureTime,
    required this.estimatedArrivalTime,
    this.actualArrivalTime,
    required this.price,
    required this.availableSeats,
    required this.status,
    this.delayMinutes = 0,
    required this.createdAt,
    required this.updatedAt,
    this.bus,
    this.company,
    this.departureStation,
    this.arrivalStation,
    this.departureCity,
    this.arrivalCity,
    this.seats,
    this.reservations,
    this.bookedSeats = 0,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as int?,
      companyId: json['company_id'] as int,
      busId: json['bus_id'] as int,
      departureStationId: json['departure_station_id'] as int,
      arrivalStationId: json['arrival_station_id'] as int,
      departureTime: DateTime.parse(json['departure_time']),
      estimatedArrivalTime: DateTime.parse(json['estimated_arrival_time']),
      actualArrivalTime: json['actual_arrival_time'] != null
          ? DateTime.parse(json['actual_arrival_time'])
          : null,
      price: (json['price'] as num).toDouble(),
      availableSeats: json['available_seats'] as int,
      status: json['status'] as String,
      delayMinutes: json['delay_minutes'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      bus: json['bus'] != null ? Bus.fromJson(json['bus']) : null,
      company: json['company'] != null ? Company.fromJson(json['company']) : null,
      departureStation: json['departure_station'] != null
          ? Station.fromJson(json['departure_station'])
          : null,
      arrivalStation: json['arrival_station'] != null
          ? Station.fromJson(json['arrival_station'])
          : null,
      departureCity: json['departure_city'] != null
          ? City.fromJson(json['departure_city'])
          : null,
      arrivalCity: json['arrival_city'] != null
          ? City.fromJson(json['arrival_city'])
          : null,
      seats: json['seats'] != null
          ? (json['seats'] as List).map((s) => Seat.fromJson(s)).toList()
          : null,
      bookedSeats: json['booked_seats'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'company_id': companyId,
      'bus_id': busId,
      'departure_station_id': departureStationId,
      'arrival_station_id': arrivalStationId,
      'departure_time': departureTime.toIso8601String(),
      'estimated_arrival_time': estimatedArrivalTime.toIso8601String(),
      if (actualArrivalTime != null)
        'actual_arrival_time': actualArrivalTime!.toIso8601String(),
      'price': price,
      'available_seats': availableSeats,
      'status': status,
      'delay_minutes': delayMinutes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (bus != null) 'bus': bus!.toJson(),
      if (company != null) 'company': company!.toJson(),
      if (departureStation != null)
        'departure_station': departureStation!.toJson(),
      if (arrivalStation != null)
        'arrival_station': arrivalStation!.toJson(),
      if (seats != null)
        'seats': seats!.map((s) => s.toJson()).toList(),
      'booked_seats': bookedSeats,
    };
  }

  // Méthodes d'utilité
  Duration get duration => estimatedArrivalTime.difference(departureTime);

  bool get isDelayed => delayMinutes > 0;

  bool get isScheduled => status == 'scheduled';

  bool get isBoarding => status == 'boarding';

  bool get isDeparted => status == 'departed';

  bool get isArrived => status == 'arrived';

  bool get isCancelled => status == 'cancelled';

  bool get isDelayedStatus => status == 'delayed';

  bool get hasAvailableSeats => availableSeats > 0;

  double get occupancyRate =>
      bus?.capacity != null && bus!.capacity > 0
          ? (bookedSeats / bus!.capacity * 100)
          : 0;

  DateTime get estimatedArrivalWithDelay =>
      estimatedArrivalTime.add(Duration(minutes: delayMinutes));

  bool get isUpcoming => departureTime.isAfter(DateTime.now());

  bool get isPast => departureTime.isBefore(DateTime.now());

  String get formattedDepartureTime =>
      '${departureTime.hour.toString().padLeft(2, '0')}:${departureTime.minute.toString().padLeft(2, '0')}';

  String get formattedEstimatedArrivalTime =>
      '${estimatedArrivalTime.hour.toString().padLeft(2, '0')}:${estimatedArrivalTime.minute.toString().padLeft(2, '0')}';

  String get formattedDepartureDate =>
      '${departureTime.day}/${departureTime.month}/${departureTime.year}';

  // Méthodes de statut
  void markAsBoarding() {
    status = 'boarding';
    updatedAt = DateTime.now();
  }

  void markAsDeparted() {
    status = 'departed';
    updatedAt = DateTime.now();
  }

  void markAsArrived() {
    status = 'arrived';
    actualArrivalTime = DateTime.now();
    updatedAt = DateTime.now();
  }

  void markAsDelayed(int minutes, {String? reason}) {
    status = 'delayed';
    delayMinutes = minutes;
    updatedAt = DateTime.now();
  }

  void markAsCancelled({String? reason}) {
    status = 'cancelled';
    updatedAt = DateTime.now();
  }

  void updateDelay(int minutes) {
    if (minutes > 0) {
      status = 'delayed';
    } else if (status == 'delayed') {
      status = 'scheduled';
    }
    delayMinutes = minutes;
    updatedAt = DateTime.now();
  }

  void updateAvailableSeats(int change) {
    availableSeats += change;
    if (availableSeats < 0) availableSeats = 0;
    updatedAt = DateTime.now();
  }

  // Validation
  List<String> validate() {
    final errors = <String>[];

    if (departureTime.isBefore(DateTime.now())) {
      errors.add('La date de départ doit être dans le futur');
    }

    if (estimatedArrivalTime.isBefore(departureTime)) {
      errors.add('L\'heure d\'arrivée estimée doit être après l\'heure de départ');
    }

    if (price <= 0) {
      errors.add('Le prix doit être supérieur à 0');
    }

    if (availableSeats < 0) {
      errors.add('Le nombre de places disponibles ne peut pas être négatif');
    }

    if (bus != null && availableSeats > bus!.capacity) {
      errors.add('Le nombre de places disponibles ne peut pas dépasser la capacité du bus');
    }

    if (!TripStatus.values.contains(status)) {
      errors.add('Statut invalide');
    }

    if (delayMinutes < 0) {
      errors.add('Le retard ne peut pas être négatif');
    }

    return errors;
  }

  // Copie
  Trip copyWith({
    int? id,
    int? companyId,
    int? busId,
    int? departureStationId,
    int? arrivalStationId,
    DateTime? departureTime,
    DateTime? estimatedArrivalTime,
    DateTime? actualArrivalTime,
    double? price,
    int? availableSeats,
    String? status,
    int? delayMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
    Bus? bus,
    Company? company,
    Station? departureStation,
    Station? arrivalStation,
    City? departureCity,
    City? arrivalCity,
    List<Seat>? seats,
    int? bookedSeats,
  }) {
    return Trip(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      busId: busId ?? this.busId,
      departureStationId: departureStationId ?? this.departureStationId,
      arrivalStationId: arrivalStationId ?? this.arrivalStationId,
      departureTime: departureTime ?? this.departureTime,
      estimatedArrivalTime: estimatedArrivalTime ?? this.estimatedArrivalTime,
      actualArrivalTime: actualArrivalTime ?? this.actualArrivalTime,
      price: price ?? this.price,
      availableSeats: availableSeats ?? this.availableSeats,
      status: status ?? this.status,
      delayMinutes: delayMinutes ?? this.delayMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      bus: bus ?? this.bus,
      company: company ?? this.company,
      departureStation: departureStation ?? this.departureStation,
      arrivalStation: arrivalStation ?? this.arrivalStation,
      departureCity: departureCity ?? this.departureCity,
      arrivalCity: arrivalCity ?? this.arrivalCity,
      seats: seats ?? this.seats,
      bookedSeats: bookedSeats ?? this.bookedSeats,
    );
  }

  @override
  String toString() {
    return 'Trip{id: $id, departure: ${departureStation?.name} → ${arrivalStation?.name}, date: $formattedDepartureDate, time: $formattedDepartureTime, status: $status, price: $price, seats: $availableSeats/$bookedSeats}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Trip &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// Enums pour les statuts
enum TripStatus {
  scheduled('scheduled', 'Programmé', Colors.blue),
  boarding('boarding', 'Embarquement', Colors.orange),
  departed('departed', 'Départ', Colors.purple),
  arrived('arrived', 'Arrivé', Colors.green),
  delayed('delayed', 'Retardé', Colors.red),
  cancelled('cancelled', 'Annulé', Colors.grey);

  final String value;
  final String label;
  final Color color;

  const TripStatus(this.value, this.label, this.color);

  static TripStatus fromValue(String value) {
    return TripStatus.values.firstWhere(
          (status) => status.value == value,
      orElse: () => TripStatus.scheduled,
    );
  }

  static String toLabel(String value) {
    return fromValue(value).label;
  }

  static Color toColor(String value) {
    return fromValue(value).color;
  }
}

// Filtres pour les trajets
class TripFilters {
  String? status;
  DateTime? dateFrom;
  DateTime? dateTo;
  String? search;
  int? companyId;
  int? busId;
  int? departureCityId;
  int? arrivalCityId;
  int? departureStationId;
  int? arrivalStationId;
  double? minPrice;
  double? maxPrice;
  int? minAvailableSeats;
  bool? upcomingOnly;
  bool? withDelayOnly;
  String? sortBy;
  bool? sortDesc;
  int? limit;
  int? offset;

  TripFilters({
    this.status,
    this.dateFrom,
    this.dateTo,
    this.search,
    this.companyId,
    this.busId,
    this.departureCityId,
    this.arrivalCityId,
    this.departureStationId,
    this.arrivalStationId,
    this.minPrice,
    this.maxPrice,
    this.minAvailableSeats,
    this.upcomingOnly,
    this.withDelayOnly,
    this.sortBy,
    this.sortDesc,
    this.limit,
    this.offset,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};

    if (status != null && status != 'all') {
      params['status'] = status;
    }

    if (dateFrom != null) {
      params['date_from'] =
      '${dateFrom!.year}-${dateFrom!.month.toString().padLeft(2, '0')}-${dateFrom!.day.toString().padLeft(2, '0')}';
    }

    if (dateTo != null) {
      params['date_to'] =
      '${dateTo!.year}-${dateTo!.month.toString().padLeft(2, '0')}-${dateTo!.day.toString().padLeft(2, '0')}';
    }

    if (search != null && search!.isNotEmpty) {
      params['search'] = search;
    }

    if (companyId != null) {
      params['company_id'] = companyId.toString();
    }

    if (busId != null) {
      params['bus_id'] = busId.toString();
    }

    if (departureCityId != null) {
      params['departure_city_id'] = departureCityId.toString();
    }

    if (arrivalCityId != null) {
      params['arrival_city_id'] = arrivalCityId.toString();
    }

    if (departureStationId != null) {
      params['departure_station_id'] = departureStationId.toString();
    }

    if (arrivalStationId != null) {
      params['arrival_station_id'] = arrivalStationId.toString();
    }

    if (minPrice != null) {
      params['min_price'] = minPrice.toString();
    }

    if (maxPrice != null) {
      params['max_price'] = maxPrice.toString();
    }

    if (minAvailableSeats != null) {
      params['min_available_seats'] = minAvailableSeats.toString();
    }

    if (upcomingOnly != null && upcomingOnly!) {
      params['upcoming_only'] = 'true';
    }

    if (withDelayOnly != null && withDelayOnly!) {
      params['with_delay_only'] = 'true';
    }

    if (sortBy != null) {
      params['sort_by'] = sortBy;
    }

    if (sortDesc != null) {
      params['sort_desc'] = sortDesc.toString();
    }

    if (limit != null) {
      params['limit'] = limit.toString();
    }

    if (offset != null) {
      params['offset'] = offset.toString();
    }

    return params;
  }

  TripFilters copyWith({
    String? status,
    DateTime? dateFrom,
    DateTime? dateTo,
    String? search,
    int? companyId,
    int? busId,
    int? departureCityId,
    int? arrivalCityId,
    int? departureStationId,
    int? arrivalStationId,
    double? minPrice,
    double? maxPrice,
    int? minAvailableSeats,
    bool? upcomingOnly,
    bool? withDelayOnly,
    String? sortBy,
    bool? sortDesc,
    int? limit,
    int? offset,
  }) {
    return TripFilters(
      status: status ?? this.status,
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      search: search ?? this.search,
      companyId: companyId ?? this.companyId,
      busId: busId ?? this.busId,
      departureCityId: departureCityId ?? this.departureCityId,
      arrivalCityId: arrivalCityId ?? this.arrivalCityId,
      departureStationId: departureStationId ?? this.departureStationId,
      arrivalStationId: arrivalStationId ?? this.arrivalStationId,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minAvailableSeats: minAvailableSeats ?? this.minAvailableSeats,
      upcomingOnly: upcomingOnly ?? this.upcomingOnly,
      withDelayOnly: withDelayOnly ?? this.withDelayOnly,
      sortBy: sortBy ?? this.sortBy,
      sortDesc: sortDesc ?? this.sortDesc,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
    );
  }
}

// Statistiques des trajets
class TripStats {
  final int totalTrips;
  final int scheduledTrips;
  final int boardingTrips;
  final int departedTrips;
  final int arrivedTrips;
  final int delayedTrips;
  final int cancelledTrips;
  final double avgDelay;
  final double potentialRevenue;
  final double expectedRevenue;
  final int totalBookedSeats;
  final double avgOccupancyRate;
  final Map<String, int> tripsByDay;
  final Map<String, double> revenueByDay;
  final Map<String, int> popularRoutes;
  final Map<String, int> tripsByStatus;

  TripStats({
    required this.totalTrips,
    required this.scheduledTrips,
    required this.boardingTrips,
    required this.departedTrips,
    required this.arrivedTrips,
    required this.delayedTrips,
    required this.cancelledTrips,
    required this.avgDelay,
    required this.potentialRevenue,
    required this.expectedRevenue,
    required this.totalBookedSeats,
    required this.avgOccupancyRate,
    required this.tripsByDay,
    required this.revenueByDay,
    required this.popularRoutes,
    required this.tripsByStatus,
  });

  factory TripStats.fromJson(Map<String, dynamic> json) {
    return TripStats(
      totalTrips: json['total_trips'] as int? ?? 0,
      scheduledTrips: json['scheduled_trips'] as int? ?? 0,
      boardingTrips: json['boarding_trips'] as int? ?? 0,
      departedTrips: json['departed_trips'] as int? ?? 0,
      arrivedTrips: json['arrived_trips'] as int? ?? 0,
      delayedTrips: json['delayed_trips'] as int? ?? 0,
      cancelledTrips: json['cancelled_trips'] as int? ?? 0,
      avgDelay: (json['avg_delay'] as num?)?.toDouble() ?? 0,
      potentialRevenue: (json['potential_revenue'] as num?)?.toDouble() ?? 0,
      expectedRevenue: (json['expected_revenue'] as num?)?.toDouble() ?? 0,
      totalBookedSeats: json['total_booked_seats'] as int? ?? 0,
      avgOccupancyRate: (json['avg_occupancy_rate'] as num?)?.toDouble() ?? 0,
      tripsByDay: Map<String, int>.from(json['trips_by_day'] ?? {}),
      revenueByDay: Map<String, double>.from(json['revenue_by_day'] ?? {}),
      popularRoutes: Map<String, int>.from(json['popular_routes'] ?? {}),
      tripsByStatus: Map<String, int>.from(json['trips_by_status'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_trips': totalTrips,
      'scheduled_trips': scheduledTrips,
      'boarding_trips': boardingTrips,
      'departed_trips': departedTrips,
      'arrived_trips': arrivedTrips,
      'delayed_trips': delayedTrips,
      'cancelled_trips': cancelledTrips,
      'avg_delay': avgDelay,
      'potential_revenue': potentialRevenue,
      'expected_revenue': expectedRevenue,
      'total_booked_seats': totalBookedSeats,
      'avg_occupancy_rate': avgOccupancyRate,
      'trips_by_day': tripsByDay,
      'revenue_by_day': revenueByDay,
      'popular_routes': popularRoutes,
      'trips_by_status': tripsByStatus,
    };
  }

  // Méthodes d'utilité
  int get activeTrips => scheduledTrips + boardingTrips + departedTrips;

  double get delayPercentage =>
      totalTrips > 0 ? (delayedTrips / totalTrips * 100) : 0;

  double get cancellationPercentage =>
      totalTrips > 0 ? (cancelledTrips / totalTrips * 100) : 0;

  double get completionPercentage =>
      totalTrips > 0 ? (arrivedTrips / totalTrips * 100) : 0;
}

// Requête de création/mise à jour de trajet
class TripRequest {
  int? id;
  int busId;
  int departureStationId;
  int arrivalStationId;
  DateTime departureTime;
  DateTime estimatedArrivalTime;
  double price;
  int availableSeats;
  String status;
  int? delayMinutes;
  Map<String, dynamic>? metadata;

  TripRequest({
    this.id,
    required this.busId,
    required this.departureStationId,
    required this.arrivalStationId,
    required this.departureTime,
    required this.estimatedArrivalTime,
    required this.price,
    required this.availableSeats,
    this.status = 'scheduled',
    this.delayMinutes,
    this.metadata,
  });

  factory TripRequest.fromTrip(Trip trip) {
    return TripRequest(
      id: trip.id,
      busId: trip.busId,
      departureStationId: trip.departureStationId,
      arrivalStationId: trip.arrivalStationId,
      departureTime: trip.departureTime,
      estimatedArrivalTime: trip.estimatedArrivalTime,
      price: trip.price,
      availableSeats: trip.availableSeats,
      status: trip.status,
      delayMinutes: trip.delayMinutes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'bus_id': busId,
      'departure_station_id': departureStationId,
      'arrival_station_id': arrivalStationId,
      'departure_time': departureTime.toIso8601String(),
      'estimated_arrival_time': estimatedArrivalTime.toIso8601String(),
      'price': price,
      'available_seats': availableSeats,
      'status': status,
      if (delayMinutes != null) 'delay_minutes': delayMinutes,
      if (metadata != null) 'metadata': metadata,
    };
  }

  List<String> validate() {
    final errors = <String>[];

    if (busId <= 0) {
      errors.add('Bus ID invalide');
    }

    if (departureStationId <= 0) {
      errors.add('Station de départ ID invalide');
    }

    if (arrivalStationId <= 0) {
      errors.add('Station d\'arrivée ID invalide');
    }

    if (departureStationId == arrivalStationId) {
      errors.add('Les stations de départ et d\'arrivée doivent être différentes');
    }

    if (departureTime.isBefore(DateTime.now())) {
      errors.add('La date de départ doit être dans le futur');
    }

    if (estimatedArrivalTime.isBefore(departureTime)) {
      errors.add('L\'heure d\'arrivée estimée doit être après l\'heure de départ');
    }

    if (price <= 0) {
      errors.add('Le prix doit être supérieur à 0');
    }

    if (availableSeats <= 0) {
      errors.add('Le nombre de places disponibles doit être supérieur à 0');
    }

    if (!TripStatus.values.contains(status)) {
      errors.add('Statut invalide');
    }

    if (delayMinutes != null && delayMinutes! < 0) {
      errors.add('Le retard ne peut pas être négatif');
    }

    return errors;
  }

  TripRequest copyWith({
    int? id,
    int? busId,
    int? departureStationId,
    int? arrivalStationId,
    DateTime? departureTime,
    DateTime? estimatedArrivalTime,
    double? price,
    int? availableSeats,
    String? status,
    int? delayMinutes,
    Map<String, dynamic>? metadata,
  }) {
    return TripRequest(
      id: id ?? this.id,
      busId: busId ?? this.busId,
      departureStationId: departureStationId ?? this.departureStationId,
      arrivalStationId: arrivalStationId ?? this.arrivalStationId,
      departureTime: departureTime ?? this.departureTime,
      estimatedArrivalTime: estimatedArrivalTime ?? this.estimatedArrivalTime,
      price: price ?? this.price,
      availableSeats: availableSeats ?? this.availableSeats,
      status: status ?? this.status,
      delayMinutes: delayMinutes ?? this.delayMinutes,
      metadata: metadata ?? this.metadata,
    );
  }
}

// Réponse de l'API pour les trajets
class TripResponse {
  final bool success;
  final String? message;
  final Trip? trip;
  final List<Trip>? trips;
  final TripStats? stats;
  final int? total;
  final int? page;
  final int? limit;
  final Map<String, dynamic>? metadata;

  TripResponse({
    required this.success,
    this.message,
    this.trip,
    this.trips,
    this.stats,
    this.total,
    this.page,
    this.limit,
    this.metadata,
  });

  factory TripResponse.fromJson(Map<String, dynamic> json) {
    return TripResponse(
      success: json['success'] as bool,
      message: json['message'] as String?,
      trip: json['trip'] != null ? Trip.fromJson(json['trip']) : null,
      trips: json['trips'] != null
          ? (json['trips'] as List).map((t) => Trip.fromJson(t)).toList()
          : null,
      stats: json['stats'] != null ? TripStats.fromJson(json['stats']) : null,
      total: json['total'] as int?,
      page: json['page'] as int?,
      limit: json['limit'] as int?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (trip != null) 'trip': trip!.toJson(),
      if (trips != null) 'trips': trips!.map((t) => t.toJson()).toList(),
      if (stats != null) 'stats': stats!.toJson(),
      if (total != null) 'total': total,
      if (page != null) 'page': page,
      if (limit != null) 'limit': limit,
      if (metadata != null) 'metadata': metadata,
    };
  }
}

// Modèles associés
class Bus {
  final int id;
  final int companyId;
  final String busNumber;
  final String plateNumber;
  final String? brand;
  final String? model;
  final int? year;
  final int capacity;
  final String? amenities;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Bus({
    required this.id,
    required this.companyId,
    required this.busNumber,
    required this.plateNumber,
    this.brand,
    this.model,
    this.year,
    required this.capacity,
    this.amenities,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Bus.fromJson(Map<String, dynamic> json) {
    return Bus(
      id: json['id'] as int,
      companyId: json['company_id'] as int,
      busNumber: json['bus_number'] as String,
      plateNumber: json['plate_number'] as String,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      year: json['year'] as int?,
      capacity: json['capacity'] as int,
      amenities: json['amenities'] as String?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'bus_number': busNumber,
      'plate_number': plateNumber,
      'brand': brand,
      'model': model,
      'year': year,
      'capacity': capacity,
      'amenities': amenities,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isActive => status == 'active';
  bool get isInMaintenance => status == 'maintenance';
  bool get isInactive => status == 'inactive';
}

class Company {
  final int id;
  final int userId;
  final String companyName;
  final String rcNumber;
  final String? taxId;
  final String phone;
  final String address;
  final String? email;
  final String? website;
  final String? logoUrl;
  final String? description;
  final DateTime createdAt;

  Company({
    required this.id,
    required this.userId,
    required this.companyName,
    required this.rcNumber,
    this.taxId,
    required this.phone,
    required this.address,
    this.email,
    this.website,
    this.logoUrl,
    this.description,
    required this.createdAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      companyName: json['company_name'] as String,
      rcNumber: json['rc_number'] as String,
      taxId: json['tax_id'] as String?,
      phone: json['phone'] as String,
      address: json['address'] as String,
      email: json['email'] as String?,
      website: json['website'] as String?,
      logoUrl: json['logo_url'] as String?,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'company_name': companyName,
      'rc_number': rcNumber,
      'tax_id': taxId,
      'phone': phone,
      'address': address,
      'email': email,
      'website': website,
      'logo_url': logoUrl,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Station {
  final int id;
  final int cityId;
  final String name;
  final String? address;
  final String? phone;
  final String? amenities;
  final City? city;

  Station({
    required this.id,
    required this.cityId,
    required this.name,
    this.address,
    this.phone,
    this.amenities,
    this.city,
  });

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['id'] as int,
      cityId: json['city_id'] as int,
      name: json['name'] as String,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      amenities: json['amenities'] as String?,
      city: json['city'] != null ? City.fromJson(json['city']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'city_id': cityId,
      'name': name,
      'address': address,
      'phone': phone,
      'amenities': amenities,
      if (city != null) 'city': city!.toJson(),
    };
  }
}

class City {
  final int id;
  final String name;
  final String? region;
  final String country;

  City({
    required this.id,
    required this.name,
    this.region,
    this.country = 'Maroc',
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'] as int,
      name: json['name'] as String,
      region: json['region'] as String?,
      country: json['country'] as String? ?? 'Maroc',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'region': region,
      'country': country,
    };
  }
}

class Seat {
  final int id;
  final int busId;
  final String seatNumber;
  final String? seatClass;
  final bool isAvailable;
  final String? features;
  final bool? isSelected;

  Seat({
    required this.id,
    required this.busId,
    required this.seatNumber,
    this.seatClass,
    required this.isAvailable,
    this.features,
    this.isSelected,
  });

  factory Seat.fromJson(Map<String, dynamic> json) {
    return Seat(
      id: json['id'] as int,
      busId: json['bus_id'] as int,
      seatNumber: json['seat_number'] as String,
      seatClass: json['class'] as String?,
      isAvailable: (json['is_available'] ?? 0) == 1,
      features: json['features'] as String?,
      isSelected: json['is_selected'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bus_id': busId,
      'seat_number': seatNumber,
      'class': seatClass,
      'is_available': isAvailable ? 1 : 0,
      'features': features,
      if (isSelected != null) 'is_selected': isSelected,
    };
  }

  String get seatLabel {
    final number = int.tryParse(seatNumber);
    if (number != null) {
      return 'Siège $number';
    }
    return seatNumber;
  }

  Color get seatColor {
    if (isSelected == true) return Colors.blue;
    if (!isAvailable) return Colors.grey;
    if (seatClass == 'first') return Colors.purple;
    if (seatClass == 'business') return Colors.orange;
    return Colors.green;
  }
}

class Reservation {
  final int id;
  final int clientId;
  final int tripId;
  final int seatId;
  final String reservationCode;
  final DateTime reservationDate;
  final String status;
  final String paymentStatus;
  final String paymentMethod;
  final double totalAmount;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Relations
  final Client? client;
  final Trip? trip;
  final Seat? seat;

  Reservation({
    required this.id,
    required this.clientId,
    required this.tripId,
    required this.seatId,
    required this.reservationCode,
    required this.reservationDate,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.totalAmount,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.client,
    this.trip,
    this.seat,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'] as int,
      clientId: json['client_id'] as int,
      tripId: json['trip_id'] as int,
      seatId: json['seat_id'] as int,
      reservationCode: json['reservation_code'] as String,
      reservationDate: DateTime.parse(json['reservation_date']),
      status: json['status'] as String,
      paymentStatus: json['payment_status'] as String,
      paymentMethod: json['payment_method'] as String,
      totalAmount: (json['total_amount'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      client: json['client'] != null ? Client.fromJson(json['client']) : null,
      trip: json['trip'] != null ? Trip.fromJson(json['trip']) : null,
      seat: json['seat'] != null ? Seat.fromJson(json['seat']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'trip_id': tripId,
      'seat_id': seatId,
      'reservation_code': reservationCode,
      'reservation_date': reservationDate.toIso8601String(),
      'status': status,
      'payment_status': paymentStatus,
      'payment_method': paymentMethod,
      'total_amount': totalAmount,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (client != null) 'client': client!.toJson(),
      if (trip != null) 'trip': trip!.toJson(),
      if (seat != null) 'seat': seat!.toJson(),
    };
  }

  bool get isConfirmed => status == 'confirmed';
  bool get isPending => status == 'pending';
  bool get isCancelled => status == 'cancelled';
  bool get isCompleted => status == 'completed';
  bool get isPaid => paymentStatus == 'paid';
  bool get isPaymentPending => paymentStatus == 'pending';
  bool get isPaymentFailed => paymentStatus == 'failed';
}

class Client {
  final int id;
  final int userId;
  final String firstName;
  final String lastName;
  final String phone;
  final String cin;
  final DateTime? dateOfBirth;
  final String? address;
  final String? email;

  Client({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.cin,
    this.dateOfBirth,
    this.address,
    this.email,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      phone: json['phone'] as String,
      cin: json['cin'] as String,
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth'])
          : null,
      address: json['address'] as String?,
      email: json['email'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'cin': cin,
      if (dateOfBirth != null)
        'date_of_birth': dateOfBirth!.toIso8601String(),
      if (address != null) 'address': address,
      if (email != null) 'email': email,
    };
  }

  String get fullName => '$firstName $lastName';
}