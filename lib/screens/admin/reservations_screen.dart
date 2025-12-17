import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  _ReservationsScreenState createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  final AdminProvider _adminProvider = AdminProvider();
  final TextEditingController _searchController = TextEditingController();

  String _selectedStatus = 'all';
  String _selectedPaymentStatus = 'all';
  String _selectedDateFilter = 'today';
  DateTime? _selectedFromDate;
  DateTime? _selectedToDate;
  int? _selectedTripId;

  bool _isLoading = false;
  bool _showFilters = false;

  final List<String> _statusOptions = [
    'all',
    'confirmed',
    'pending',
    'cancelled',
    'completed'
  ];

  final Map<String, String> _statusLabels = {
    'all': 'Tous',
    'confirmed': 'Confirmée',
    'pending': 'En attente',
    'cancelled': 'Annulée',
    'completed': 'Terminée',
  };

  final Map<String, String> _paymentStatusLabels = {
    'all': 'Tous',
    'paid': 'Payé',
    'pending': 'En attente',
    'failed': 'Échoué',
  };

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() => _isLoading = true);

    String dateFrom = '';
    String dateTo = '';

    final now = DateTime.now();
    switch (_selectedDateFilter) {
      case 'today':
        dateFrom = DateFormat('yyyy-MM-dd').format(now);
        dateTo = DateFormat('yyyy-MM-dd').format(now);
        break;
      case 'week':
        dateFrom = DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 7)));
        dateTo = DateFormat('yyyy-MM-dd').format(now);
        break;
      case 'month':
        dateFrom = DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 30)));
        dateTo = DateFormat('yyyy-MM-dd').format(now);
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

    await _adminProvider.loadReservations(
      status: _selectedStatus,
      dateFrom: dateFrom,
      dateTo: dateTo,
      search: _searchController.text,
      tripId: _selectedTripId,
    );

    setState(() => _isLoading = false);
  }

  void _showReservationDetails(Map<String, dynamic> reservation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ReservationDetailsSheet(reservation: reservation),
    );
  }

  void _updateReservationStatus(int reservationId, String currentStatus) {
    final availableStatuses = _statusOptions.where((s) => s != 'all' && s != currentStatus).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Changer le statut'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final status in availableStatuses)
              ListTile(
                title: Text(_statusLabels[status]!),
                onTap: () async {
                  Navigator.pop(context);

                  final result = await _adminProvider.updateReservationStatus(
                    reservationId,
                    status,
                  );

                  if (result['success']) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Statut changé en ${_statusLabels[status]}')),
                    );
                    await _loadReservations();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erreur: ${result['message']}')),
                    );
                  }
                },
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exporter les réservations'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('Export PDF'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Exporter en PDF
              },
            ),
            ListTile(
              leading: const Icon(Icons.grid_on),
              title: const Text('Export Excel'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Exporter en Excel
              },
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Export CSV'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Exporter en CSV
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Color _getPaymentStatusColor(String status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reservations = _adminProvider.reservations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Réservations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              setState(() => _showFilters = !_showFilters);
            },
          ),
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _showExportDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReservations,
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
                labelText: 'Rechercher par code, nom, téléphone...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _loadReservations();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) => _loadReservations(),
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
                      const Text('Statut:'),
                      const SizedBox(width: 8),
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
                          _loadReservations();
                        },
                      ),
                      const SizedBox(width: 16),
                      const Text('Paiement:'),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _selectedPaymentStatus,
                        items: _paymentStatusLabels.entries.map((entry) {
                          return DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedPaymentStatus = value!);
                          _loadReservations();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedDateFilter,
                          decoration: const InputDecoration(
                            labelText: 'Période',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'today',
                              child: Text("Aujourd'hui"),
                            ),
                            DropdownMenuItem(
                              value: 'week',
                              child: Text('7 derniers jours'),
                            ),
                            DropdownMenuItem(
                              value: 'month',
                              child: Text('30 derniers jours'),
                            ),
                            DropdownMenuItem(
                              value: 'custom',
                              child: Text('Personnalisée'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() => _selectedDateFilter = value!);
                            _loadReservations();
                          },
                        ),
                      ),
                    ],
                  ),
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
                  value: reservations.length.toString(),
                  label: 'Total',
                  icon: Icons.confirmation_number,
                  color: Colors.blue,
                ),
                _buildStatItem(
                  value: reservations.where((r) => r['status'] == 'confirmed').length.toString(),
                  label: 'Confirmées',
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                _buildStatItem(
                  value: reservations.where((r) => r['payment_status'] == 'paid').length.toString(),
                  label: 'Payées',
                  icon: Icons.payments,
                  color: Colors.green,
                ),
                _buildStatItem(
                  value: '${_calculateTotalRevenue().toStringAsFixed(0)} MAD',
                  label: 'Revenu',
                  icon: Icons.attach_money,
                  color: Colors.green,
                ),
              ],
            ),
          ),

          // Liste des réservations
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : reservations.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.confirmation_number, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucune réservation trouvée',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reservations.length,
              itemBuilder: (context, index) {
                final reservation = reservations[index];
                return ReservationCard(
                  reservation: reservation,
                  onTap: () => _showReservationDetails(reservation),
                  onUpdateStatus: () => _updateReservationStatus(
                    reservation['id'],
                    reservation['status'],
                  ),
                  statusColor: _getStatusColor(reservation['status']),
                  paymentStatusColor: _getPaymentStatusColor(reservation['payment_status']),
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
            fontSize: 16,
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

  double _calculateTotalRevenue() {
    double total = 0;
    for (final reservation in _adminProvider.reservations) {
      if (reservation['payment_status'] == 'paid') {
        total += (reservation['total_amount'] ?? 0).toDouble();
      }
    }
    return total;
  }
}

class ReservationCard extends StatelessWidget {
  final Map<String, dynamic> reservation;
  final VoidCallback onTap;
  final VoidCallback onUpdateStatus;
  final Color statusColor;
  final Color paymentStatusColor;

  const ReservationCard({
    super.key,
    required this.reservation,
    required this.onTap,
    required this.onUpdateStatus,
    required this.statusColor,
    required this.paymentStatusColor,
  });

  @override
  Widget build(BuildContext context) {
    final departureTime = DateTime.parse(reservation['departure_time']);
    final reservationDate = DateTime.parse(reservation['reservation_date']);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // En-tête avec code de réservation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    reservation['reservation_code'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      _getStatusLabel(reservation['status']),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Informations client
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${reservation['first_name']} ${reservation['last_name']}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  Text(
                    reservation['phone'] ?? '',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Informations trajet
              Row(
                children: [
                  const Icon(Icons.route, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${reservation['departure_station']} → ${reservation['arrival_station']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Date et heure
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('dd/MM/yyyy').format(departureTime),
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.schedule, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('HH:mm').format(departureTime),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Détails financiers
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.confirmation_number, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            'Siège ${reservation['seat_number']}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.directions_bus, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            'Bus ${reservation['bus_number']}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${reservation['total_amount']} MAD',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: paymentStatusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _getPaymentStatusLabel(reservation['payment_status']),
                          style: TextStyle(
                            color: paymentStatusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onUpdateStatus,
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Changer statut'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        side: const BorderSide(color: Colors.blue),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.print, color: Colors.green),
                    onPressed: () {
                      // TODO: Imprimer le billet
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.message, color: Colors.orange),
                    onPressed: () {
                      // TODO: Envoyer un message au client
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'confirmed': return 'Confirmée';
      case 'pending': return 'En attente';
      case 'cancelled': return 'Annulée';
      case 'completed': return 'Terminée';
      default: return status;
    }
  }

  String _getPaymentStatusLabel(String status) {
    switch (status) {
      case 'paid': return 'Payé';
      case 'pending': return 'En attente';
      case 'failed': return 'Échoué';
      default: return status;
    }
  }
}

class ReservationDetailsSheet extends StatelessWidget {
  final Map<String, dynamic> reservation;

  const ReservationDetailsSheet({super.key, required this.reservation});

  @override
  Widget build(BuildContext context) {
    final departureTime = DateTime.parse(reservation['departure_time']);
    final arrivalTime = DateTime.parse(reservation['estimated_arrival_time']);
    final reservationDate = DateTime.parse(reservation['reservation_date']);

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
              const Text(
                'Détails de la réservation',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Code de réservation
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Text(
                    reservation['reservation_code'],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      color: Colors.blue,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Informations client
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informations client',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildClientInfoItem(
                        icon: Icons.person,
                        label: 'Nom complet:',
                        value: '${reservation['first_name']} ${reservation['last_name']}',
                      ),
                      _buildClientInfoItem(
                        icon: Icons.phone,
                        label: 'Téléphone:',
                        value: reservation['phone'] ?? 'Non disponible',
                      ),
                      _buildClientInfoItem(
                        icon: Icons.email,
                        label: 'Email:',
                        value: reservation['email'] ?? 'Non disponible',
                      ),
                      _buildClientInfoItem(
                        icon: Icons.calendar_today,
                        label: 'Date réservation:',
                        value: DateFormat('dd/MM/yyyy HH:mm').format(reservationDate),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Informations trajet
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informations trajet',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildTripInfoItem(
                        label: 'Compagnie:',
                        value: reservation['company_name'],
                      ),
                      _buildTripInfoItem(
                        label: 'Trajet:',
                        value: '${reservation['departure_station']} → ${reservation['arrival_station']}',
                      ),
                      _buildTripInfoItem(
                        label: 'Date et heure:',
                        value: DateFormat('EEEE d MMMM yyyy HH:mm', 'fr_FR').format(departureTime),
                      ),
                      _buildTripInfoItem(
                        label: 'Arrivée estimée:',
                        value: DateFormat('HH:mm').format(arrivalTime),
                      ),
                      _buildTripInfoItem(
                        label: 'Bus:',
                        value: '${reservation['bus_number']} - Siège ${reservation['seat_number']}',
                      ),
                      if (reservation['trip_status'] == 'delayed' && reservation['delay_minutes'] > 0)
                        _buildTripInfoItem(
                          label: 'Retard:',
                          value: '${reservation['delay_minutes']} minutes',
                          isWarning: true,
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Informations financières
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informations financières',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Montant total:'),
                          Text(
                            '${reservation['total_amount']} MAD',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Statut paiement:'),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getPaymentStatusColor(reservation['payment_status']).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getPaymentStatusLabel(reservation['payment_status']),
                              style: TextStyle(
                                color: _getPaymentStatusColor(reservation['payment_status']),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Méthode paiement:'),
                          Text(
                            _getPaymentMethodLabel(reservation['payment_method']),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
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
                      onPressed: () {
                        // TODO: Imprimer le billet
                      },
                      icon: const Icon(Icons.print),
                      label: const Text('Imprimer billet'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Envoyer email
                      },
                      icon: const Icon(Icons.email),
                      label: const Text('Envoyer email'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: () {
                  // TODO: Voir l'historique du client
                },
                icon: const Icon(Icons.history),
                label: const Text('Voir historique client'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClientInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripInfoItem({
    required String label,
    required String value,
    bool isWarning = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              color: isWarning ? Colors.red : null,
              fontWeight: isWarning ? FontWeight.bold : null,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPaymentStatusColor(String status) {
    switch (status) {
      case 'paid': return Colors.green;
      case 'pending': return Colors.orange;
      case 'failed': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _getPaymentStatusLabel(String status) {
    switch (status) {
      case 'paid': return 'Payé';
      case 'pending': return 'En attente';
      case 'failed': return 'Échoué';
      default: return status;
    }
  }

  String _getPaymentMethodLabel(String method) {
    switch (method) {
      case 'cash': return 'Espèces';
      case 'card': return 'Carte bancaire';
      case 'mobile': return 'Paiement mobile';
      default: return method;
    }
  }
}