import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../services/api_service.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  _TripsScreenState createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  final AdminProvider _adminProvider = AdminProvider();
  final TextEditingController _searchController = TextEditingController();
  final ApiService _apiService = ApiService();

  String _selectedStatus = 'all';
  String _selectedDateFilter = 'today';
  DateTime? _selectedFromDate;
  DateTime? _selectedToDate;

  bool _isLoading = false;
  bool _showFilters = false;

  final List<String> _statusOptions = [
    'all',
    'scheduled',
    'boarding',
    'departed',
    'arrived',
    'delayed',
    'cancelled'
  ];

  final Map<String, String> _statusLabels = {
    'all': 'Tous',
    'scheduled': 'Programmé',
    'boarding': 'Embarquement',
    'departed': 'Départ',
    'arrived': 'Arrivé',
    'delayed': 'Retardé',
    'cancelled': 'Annulé',
  };

  final Map<String, String> _dateFilterOptions = {
    'today': "Aujourd'hui",
    'tomorrow': 'Demain',
    'week': 'Cette semaine',
    'month': 'Ce mois',
    'custom': 'Personnalisé',
  };

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await _loadTrips();
  }

  Future<void> _loadTrips() async {
    if (mounted) setState(() => _isLoading = true);

    String dateFrom = '';
    String dateTo = '';

    final now = DateTime.now();
    switch (_selectedDateFilter) {
      case 'today':
        dateFrom = DateFormat('yyyy-MM-dd').format(now);
        dateTo = DateFormat('yyyy-MM-dd').format(now);
        break;
      case 'tomorrow':
        final tomorrow = now.add(const Duration(days: 1));
        dateFrom = DateFormat('yyyy-MM-dd').format(tomorrow);
        dateTo = DateFormat('yyyy-MM-dd').format(tomorrow);
        break;
      case 'week':
        dateFrom = DateFormat('yyyy-MM-dd').format(now);
        dateTo = DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 7)));
        break;
      case 'month':
        dateFrom = DateFormat('yyyy-MM-dd').format(now);
        dateTo = DateFormat('yyyy-MM-dd').format(now.add(const Duration(days: 30)));
        break;
      case 'custom':
        if (_selectedFromDate != null) {
          dateFrom = DateFormat('yyyy-MM-dd').format(_selectedFromDate!);
        }
        if (_selectedToDate != null) {
          dateTo = DateFormat('yyyy-MM-dd').format(_selectedToDate!);
        }
        break;
    }

    try {
      await _adminProvider.loadTrips(
        status: _selectedStatus,
        dateFrom: dateFrom,
        dateTo: dateTo,
        search: _searchController.text,
      );
    } catch (e) {
      print('Erreur lors du chargement des trajets: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDate(BuildContext context, bool isFromDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isFromDate
          ? (_selectedFromDate ?? DateTime.now())
          : (_selectedToDate ?? DateTime.now().add(const Duration(days: 7))),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isFromDate) {
          _selectedFromDate = picked;
          if (_selectedToDate != null && _selectedToDate!.isBefore(picked)) {
            _selectedToDate = picked.add(const Duration(days: 1));
          }
        } else {
          _selectedToDate = picked;
        }
      });
      await _loadTrips();
    }
  }

  void _showTripDetails(Map<String, dynamic> trip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => TripDetailsSheet(
        trip: trip,
        onViewReservations: () => _viewTripReservations(trip),
        onManageAlerts: () => _manageTripAlerts(trip),
      ),
    );
  }

  void _showUpdateStatusDialog(Map<String, dynamic> trip) {
    final currentStatus = trip['status'];
    String? selectedStatus = currentStatus;
    final TextEditingController alertController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Mettre à jour le statut'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Nouveau statut',
                    border: OutlineInputBorder(),
                  ),
                  items: _statusOptions.where((s) => s != 'all').map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(_statusLabels[status]!),
                    );
                  }).toList(),
                  onChanged: (newStatus) {
                    setStateDialog(() => selectedStatus = newStatus);
                  },
                ),
                if (selectedStatus != null && selectedStatus != currentStatus)
                  ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: alertController,
                      decoration: const InputDecoration(
                        labelText: 'Message d\'alerte (optionnel)',
                        border: OutlineInputBorder(),
                        hintText: 'Ex: Le trajet est maintenant en embarquement',
                      ),
                      maxLines: 3,
                    ),
                  ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (selectedStatus != null && selectedStatus != currentStatus) {
                    Navigator.pop(context);
                    await _updateTripStatus(
                      trip['id'],
                      selectedStatus!,
                      alertController.text.isNotEmpty ? alertController.text : null,
                    );
                  }
                },
                child: const Text('Mettre à jour'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _updateTripStatus(int tripId, String status, [String? alertMessage]) async {
    setState(() => _isLoading = true);

    final result = await _adminProvider.updateTripStatus(
      tripId,
      status,
      alertMessage: alertMessage,
    );

    setState(() => _isLoading = false);

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Statut mis à jour: ${_statusLabels[status]}')),
      );
      await _loadTrips();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${result['message']}')),
      );
    }
  }

  void _showDelayDialog(Map<String, dynamic> trip) {
    final delayController = TextEditingController();
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déclarer un retard'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: delayController,
              decoration: const InputDecoration(
                labelText: 'Retard (minutes)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer le retard';
                }
                final minutes = int.tryParse(value);
                if (minutes == null || minutes < 0) {
                  return 'Veuillez entrer un nombre valide';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Raison du retard',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final delayMinutes = int.tryParse(delayController.text);
              if (delayMinutes != null && delayMinutes >= 0) {
                Navigator.pop(context);
                await _updateTripDelay(
                  trip['id'],
                  delayMinutes,
                  reasonController.text,
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Veuillez entrer un retard valide')),
                );
              }
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateTripDelay(int tripId, int delayMinutes, String delayReason) async {
    setState(() => _isLoading = true);

    final result = await _adminProvider.updateTripDelay(
      tripId,
      delayMinutes,
      delayReason,
    );

    setState(() => _isLoading = false);

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Retard déclaré avec succès')),
      );
      await _loadTrips();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${result['message']}')),
      );
    }
  }

  void _showDeleteTripDialog(Map<String, dynamic> trip) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le trajet'),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer le trajet '
              '${trip['departure_city']} → ${trip['arrival_city']} '
              'du ${DateFormat('dd/MM/yyyy').format(DateTime.parse(trip['departure_time']))} ?\n\n'
              'Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteTrip(trip['id']);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTrip(int tripId) async {
    setState(() => _isLoading = true);

    final result = await _adminProvider.deleteTrip(tripId);

    setState(() => _isLoading = false);

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trajet supprimé avec succès')),
      );
      await _loadTrips();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${result['message']}')),
      );
    }
  }

  void _viewTripReservations(Map<String, dynamic> trip) {
    // Naviguer vers l'écran des réservations avec filtre
    Navigator.pop(context); // Fermer le modal
    // TODO: Implémenter la navigation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Navigation vers réservations du trajet ${trip['id']}')),
    );
  }

  void _manageTripAlerts(Map<String, dynamic> trip) {
    // Naviguer vers l'écran des alertes
    Navigator.pop(context); // Fermer le modal
    // TODO: Implémenter la navigation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Navigation vers alertes du trajet ${trip['id']}')),
    );
  }

  void _showCreateTripDialog() {
    showDialog(
      context: context,
      builder: (context) => CreateTripDialog(
        onCreateSuccess: () => _loadTrips(),
      ),
    );
  }

  void _showTripContextMenu(Map<String, dynamic> trip, BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.list, color: Colors.blue),
              title: const Text('Voir les réservations'),
              onTap: () {
                Navigator.pop(context);
                _viewTripReservations(trip);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active, color: Colors.orange),
              title: const Text('Gérer les alertes'),
              onTap: () {
                Navigator.pop(context);
                _manageTripAlerts(trip);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.green),
              title: const Text('Modifier le trajet'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implémenter l'édition
                _showEditTripDialog(trip);
              },
            ),
            ListTile(
              leading: const Icon(Icons.content_copy, color: Colors.purple),
              title: const Text('Dupliquer le trajet'),
              onTap: () {
                Navigator.pop(context);
                _duplicateTrip(trip);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Supprimer le trajet'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteTripDialog(trip);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditTripDialog(Map<String, dynamic> trip) {
    // TODO: Implémenter le dialog d'édition
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Édition de trajet - Fonctionnalité à venir')),
    );
  }

  Future<void> _duplicateTrip(Map<String, dynamic> trip) async {
    final newDepartureTime = DateTime.parse(trip['departure_time']).add(const Duration(days: 1));
    final newArrivalTime = DateTime.parse(trip['estimated_arrival_time']).add(const Duration(days: 1));

    final newTripData = {
      'bus_id': trip['bus_id'],
      'departure_station_id': trip['departure_station_id'],
      'arrival_station_id': trip['arrival_station_id'],
      'departure_time': newDepartureTime.toIso8601String(),
      'estimated_arrival_time': newArrivalTime.toIso8601String(),
      'price': trip['price'],
      'available_seats': trip['capacity'],
      'status': 'scheduled',
    };

    setState(() => _isLoading = true);

    final result = await _adminProvider.createTrip(newTripData);

    setState(() => _isLoading = false);

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trajet dupliqué avec succès')),
      );
      await _loadTrips();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${result['message']}')),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'scheduled':
        return Colors.blue;
      case 'boarding':
        return Colors.orange;
      case 'departed':
        return Colors.purple;
      case 'arrived':
        return Colors.green;
      case 'delayed':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final trips = _adminProvider.trips;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Trajets'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateTripDialog,
            tooltip: 'Créer un trajet',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              setState(() => _showFilters = !_showFilters);
            },
            tooltip: 'Filtres',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTrips,
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Rechercher un trajet',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _loadTrips();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) => _loadTrips(),
            ),
          ),

          // Filtres
          if (_showFilters)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[50],
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text('Filtres:'),
                      const SizedBox(width: 16),
                      DropdownButton<String>(
                        value: _selectedStatus,
                        items: _statusOptions.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(_statusLabels[status]!),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedStatus = value!);
                          _loadTrips();
                        },
                      ),
                      const SizedBox(width: 16),
                      DropdownButton<String>(
                        value: _selectedDateFilter,
                        items: _dateFilterOptions.entries.map((entry) {
                          return DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedDateFilter = value!);
                          _loadTrips();
                        },
                      ),
                    ],
                  ),

                  if (_selectedDateFilter == 'custom') ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, true),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedFromDate != null
                                        ? DateFormat('dd/MM/yyyy').format(_selectedFromDate!)
                                        : 'Date de début',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text('à'),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, false),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today, size: 16),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedToDate != null
                                        ? DateFormat('dd/MM/yyyy').format(_selectedToDate!)
                                        : 'Date de fin',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

          // Statistiques
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  value: trips.length.toString(),
                  label: 'Total',
                  icon: Icons.route,
                  color: Colors.blue,
                ),
                _buildStatItem(
                  value: trips.where((t) => t['status'] == 'scheduled').length.toString(),
                  label: 'Programmés',
                  icon: Icons.schedule,
                  color: Colors.blue,
                ),
                _buildStatItem(
                  value: trips.where((t) => t['status'] == 'delayed').length.toString(),
                  label: 'Retardés',
                  icon: Icons.schedule,
                  color: Colors.red,
                ),
                _buildStatItem(
                  value: trips.where((t) => t['status'] == 'arrived').length.toString(),
                  label: 'Terminés',
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
              ],
            ),
          ),

          // Liste des trajets
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : trips.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.route, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucun trajet trouvé',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: trips.length,
              itemBuilder: (context, index) {
                final trip = trips[index];
                return TripCard(
                  trip: trip,
                  onTap: () => _showTripDetails(trip),
                  onLongPress: () => _showTripContextMenu(trip, context),
                  onUpdateStatus: () => _showUpdateStatusDialog(trip),
                  onDelay: () => _showDelayDialog(trip),
                  statusColor: _getStatusColor(trip['status']),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

class TripCard extends StatelessWidget {
  final Map<String, dynamic> trip;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onUpdateStatus;
  final VoidCallback onDelay;
  final Color statusColor;

  const TripCard({
    super.key,
    required this.trip,
    required this.onTap,
    required this.onLongPress,
    required this.onUpdateStatus,
    required this.onDelay,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    final departureTime = DateTime.parse(trip['departure_time']);
    final arrivalTime = DateTime.parse(trip['estimated_arrival_time']);
    final bookedSeats = trip['booked_seats'] ?? 0;
    final capacity = trip['capacity'];
    final delayMinutes = trip['delay_minutes'] ?? 0;
    final price = trip['price'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // En-tête
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${trip['departure_city']} → ${trip['arrival_city']}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${DateFormat('HH:mm').format(departureTime)} - ${DateFormat('HH:mm').format(arrivalTime)}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      _getStatusLabel(trip['status']),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Détails
              Row(
                children: [
                  // Bus
                  _buildDetailItem(
                    icon: Icons.directions_bus,
                    text: 'Bus ${trip['bus_number']}',
                  ),
                  const SizedBox(width: 16),

                  // Places
                  _buildDetailItem(
                    icon: Icons.people,
                    text: '$bookedSeats/$capacity places',
                  ),
                  const Spacer(),

                  // Prix
                  Text(
                    '$price MAD',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Stations
              Text(
                '${trip['departure_station']} → ${trip['arrival_station']}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // Retard
              if (delayMinutes > 0) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 16, color: Colors.red),
                    const SizedBox(width: 4),
                    Text(
                      'Retard: $delayMinutes minutes',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 12),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onUpdateStatus,
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Statut'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        side: const BorderSide(color: Colors.blue),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onDelay,
                      icon: const Icon(Icons.schedule, size: 16),
                      label: const Text('Retard'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange,
                        side: const BorderSide(color: Colors.orange),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'scheduled':
        return 'Programmé';
      case 'boarding':
        return 'Embarquement';
      case 'departed':
        return 'Départ';
      case 'arrived':
        return 'Arrivé';
      case 'delayed':
        return 'Retardé';
      case 'cancelled':
        return 'Annulé';
      default:
        return status;
    }
  }
}

class TripDetailsSheet extends StatelessWidget {
  final Map<String, dynamic> trip;
  final VoidCallback onViewReservations;
  final VoidCallback onManageAlerts;

  const TripDetailsSheet({
    super.key,
    required this.trip,
    required this.onViewReservations,
    required this.onManageAlerts,
  });

  @override
  Widget build(BuildContext context) {
    final departureTime = DateTime.parse(trip['departure_time']);
    final arrivalTime = DateTime.parse(trip['estimated_arrival_time']);
    final duration = arrivalTime.difference(departureTime);
    final bookedSeats = trip['booked_seats'] ?? 0;
    final capacity = trip['capacity'];
    final delayMinutes = trip['delay_minutes'] ?? 0;
    final occupancyRate = capacity > 0 ? (bookedSeats / capacity * 100) : 0;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Détails du trajet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Informations principales
              _buildDetailRow(
                label: 'Compagnie:',
                value: trip['company_name'] ?? 'N/A',
              ),
              _buildDetailRow(
                label: 'Bus:',
                value: '${trip['bus_number']} (${trip['plate_number']})',
              ),
              _buildDetailRow(
                label: 'Date:',
                value: DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(departureTime),
              ),

              const SizedBox(height: 16),

              // Horaires
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Text(
                                DateFormat('HH:mm').format(departureTime),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                trip['departure_city'],
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                trip['departure_station'],
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                '${duration.inHours}h${duration.inMinutes.remainder(60).toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Icon(Icons.arrow_forward, color: Colors.blue),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                DateFormat('HH:mm').format(arrivalTime),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                trip['arrival_city'],
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                trip['arrival_station'],
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      if (delayMinutes > 0) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.schedule, color: Colors.red),
                              const SizedBox(width: 8),
                              Text(
                                'Retard: $delayMinutes minutes',
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Statistiques
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Occupation',
                      value: '${occupancyRate.toStringAsFixed(1)}%',
                      subtitle: '$bookedSeats/$capacity places',
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      title: 'Prix',
                      value: '${trip['price']} MAD',
                      subtitle: 'Par place',
                      color: Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Adresses
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Adresses des gares',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildAddressItem(
                        station: trip['departure_station'],
                        address: trip['departure_address'],
                      ),
                      const SizedBox(height: 8),
                      _buildAddressItem(
                        station: trip['arrival_station'],
                        address: trip['arrival_address'],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Boutons d'action
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onViewReservations,
                      icon: const Icon(Icons.list),
                      label: const Text('Voir réservations'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onManageAlerts,
                      icon: const Icon(Icons.notifications_active),
                      label: const Text('Gérer alertes'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressItem({required String station, String? address}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          station,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (address != null) ...[
          const SizedBox(height: 4),
          Text(
            address,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ],
    );
  }
}

class CreateTripDialog extends StatefulWidget {
  final VoidCallback onCreateSuccess;

  const CreateTripDialog({
    super.key,
    required this.onCreateSuccess,
  });

  @override
  _CreateTripDialogState createState() => _CreateTripDialogState();
}

class _CreateTripDialogState extends State<CreateTripDialog> {
  final _formKey = GlobalKey<FormState>();
  final AdminProvider _adminProvider = AdminProvider();

  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();

  DateTime? _selectedDepartureDate;
  TimeOfDay? _selectedDepartureTime;
  TimeOfDay? _selectedArrivalTime;
  int? _selectedBusId;
  int? _selectedDepartureStationId;
  int? _selectedArrivalStationId;

  bool _isLoading = false;
  bool _loadingResources = false;
  List<dynamic> _buses = [];
  List<dynamic> _stations = [];

  @override
  void initState() {
    super.initState();
    _loadResources();
  }

  Future<void> _loadResources() async {
    setState(() => _loadingResources = true);
    try {
      await Future.wait([
        _loadBuses(),
        _loadStations(),
      ]);
    } catch (e) {
      print('Erreur lors du chargement des ressources: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      setState(() => _loadingResources = false);
    }
  }

  Future<void> _loadBuses() async {
    try {
      _buses = await _adminProvider.getAvailableBuses();
      if (_buses.isNotEmpty) {
        _selectedBusId = _buses[0]['id'];
        _capacityController.text = _buses[0]['capacity'].toString();
      }
    } catch (e) {
      print('Erreur chargement bus: $e');
    }
  }

  Future<void> _loadStations() async {
    try {
      _stations = await _adminProvider.getStations();
      if (_stations.isNotEmpty) {
        _selectedDepartureStationId = _stations[0]['id'];
        _selectedArrivalStationId = _stations.length > 1 ? _stations[1]['id'] : _stations[0]['id'];
      }
    } catch (e) {
      print('Erreur chargement stations: $e');
    }
  }

  Future<void> _selectDateTime(BuildContext context, bool isDeparture) async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          if (isDeparture) {
            _selectedDepartureDate = date;
            _selectedDepartureTime = time;
          } else {
            _selectedArrivalTime = time;
          }
        });
      }
    }
  }

  Future<void> _createTrip() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDepartureDate == null ||
        _selectedDepartureTime == null ||
        _selectedArrivalTime == null ||
        _selectedBusId == null ||
        _selectedDepartureStationId == null ||
        _selectedArrivalStationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
      return;
    }

    final departureDateTime = DateTime(
      _selectedDepartureDate!.year,
      _selectedDepartureDate!.month,
      _selectedDepartureDate!.day,
      _selectedDepartureTime!.hour,
      _selectedDepartureTime!.minute,
    );

    DateTime arrivalDateTime = DateTime(
      _selectedDepartureDate!.year,
      _selectedDepartureDate!.month,
      _selectedDepartureDate!.day,
      _selectedArrivalTime!.hour,
      _selectedArrivalTime!.minute,
    );

    if (arrivalDateTime.isBefore(departureDateTime)) {
      arrivalDateTime = arrivalDateTime.add(const Duration(days: 1));
    }

    final tripData = {
      'bus_id': _selectedBusId,
      'departure_station_id': _selectedDepartureStationId,
      'arrival_station_id': _selectedArrivalStationId,
      'departure_time': departureDateTime.toIso8601String(),
      'estimated_arrival_time': arrivalDateTime.toIso8601String(),
      'price': double.parse(_priceController.text),
      'available_seats': int.parse(_capacityController.text),
      'status': 'scheduled',
    };

    setState(() => _isLoading = true);

    try {
      final result = await _adminProvider.createTrip(tripData);

      if (result['success']) {
        Navigator.pop(context);
        widget.onCreateSuccess();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trajet créé avec succès')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${result['message']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String? _getStationName(int? stationId) {
    if (stationId == null) return null;
    final station = _stations.firstWhere(
          (s) => s['id'] == stationId,
      orElse: () => {'name': 'Inconnue', 'city_name': ''},
    );
    return '${station['name']} - ${station['city_name']}';
  }

  String? _getBusInfo(int? busId) {
    if (busId == null) return null;
    final bus = _buses.firstWhere(
          (b) => b['id'] == busId,
      orElse: () => {'bus_number': 'Inconnu', 'capacity': 0},
    );
    return 'Bus ${bus['bus_number']} (${bus['capacity']} places)';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Créer un nouveau trajet'),
      content: SingleChildScrollView(
        child: _loadingResources
            ? const Center(child: CircularProgressIndicator())
            : Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Station de départ
              DropdownButtonFormField<int?>(
                value: _selectedDepartureStationId,
                decoration: const InputDecoration(
                  labelText: 'Station de départ *',
                  border: OutlineInputBorder(),
                ),
                items: _stations.map<DropdownMenuItem<int?>>((station) {
                  return DropdownMenuItem<int?>(
                    value: station['id'] as int?,
                    child: Text('${station['name']} - ${station['city_name']}'),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedDepartureStationId = value),
                validator: (value) {
                  if (value == null) return 'Veuillez sélectionner une station';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Station d'arrivée
              DropdownButtonFormField<int?>(
                value: _selectedArrivalStationId,
                decoration: const InputDecoration(
                  labelText: 'Station d\'arrivée *',
                  border: OutlineInputBorder(),
                ),
                items: _stations.map<DropdownMenuItem<int?>>((station) {
                  return DropdownMenuItem<int?>(
                    value: station['id'] as int?,
                    child: Text('${station['name']} - ${station['city_name']}'),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedArrivalStationId = value),
                validator: (value) {
                  if (value == null) return 'Veuillez sélectionner une station';
                  if (value == _selectedDepartureStationId) {
                    return 'Les stations doivent être différentes';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Bus
              DropdownButtonFormField<int?>(
                value: _selectedBusId,
                decoration: const InputDecoration(
                  labelText: 'Bus *',
                  border: OutlineInputBorder(),
                ),
                items: _buses.map<DropdownMenuItem<int?>>((bus) {
                  return DropdownMenuItem<int?>(
                    value: bus['id'] as int?,
                    child: Text('Bus ${bus['bus_number']} (${bus['capacity']} places)'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedBusId = value);
                  if (value != null) {
                    final bus = _buses.firstWhere((b) => b['id'] == value);
                    _capacityController.text = bus['capacity'].toString();
                  }
                },
                validator: (value) {
                  if (value == null) return 'Veuillez sélectionner un bus';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Date et heure de départ
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDateTime(context, true),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Départ',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedDepartureDate != null && _selectedDepartureTime != null
                                  ? '${DateFormat('dd/MM/yyyy').format(_selectedDepartureDate!)} ${_selectedDepartureTime!.format(context)}'
                                  : 'Sélectionner',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDateTime(context, false),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Arrivée estimée',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedArrivalTime != null
                                  ? _selectedArrivalTime!.format(context)
                                  : 'Sélectionner',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Prix
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Prix (MAD) *',
                  border: OutlineInputBorder(),
                  prefixText: 'MAD ',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un prix';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Veuillez entrer un nombre valide';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Capacité
              TextFormField(
                controller: _capacityController,
                decoration: const InputDecoration(
                  labelText: 'Places disponibles *',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le nombre de places';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Veuillez entrer un nombre valide';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _isLoading || _loadingResources ? null : _createTrip,
          child: _isLoading
              ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(),
          )
              : const Text('Créer'),
        ),
      ],
    );
  }
}