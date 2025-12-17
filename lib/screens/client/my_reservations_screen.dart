import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/client_provider.dart';

class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  _MyReservationsScreenState createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  final ClientProvider _clientProvider = ClientProvider();
  String _selectedFilter = 'all';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() => _isLoading = true);
    await _clientProvider.loadMyReservations();
    setState(() => _isLoading = false);
  }

  void _showReservationDetails(Map<String, dynamic> reservation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ReservationDetailsSheet(reservation: reservation),
    );
  }

  void _showCancelDialog(int reservationId, String reservationCode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler la réservation'),
        content: Text(
          'Êtes-vous sûr de vouloir annuler la réservation $reservationCode ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Non'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _cancelReservation(reservationId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelReservation(int reservationId) async {
    try {
      await _clientProvider.cancelReservation(reservationId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Réservation annulée avec succès')),
      );
      await _loadReservations();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  List<dynamic> _getFilteredReservations() {
    final reservations = _clientProvider.myReservations;

    if (_selectedFilter == 'all') {
      return reservations;
    } else if (_selectedFilter == 'upcoming') {
      return reservations.where((r) {
        final departureTime = DateTime.parse(r['departure_time']);
        return departureTime.isAfter(DateTime.now()) && r['status'] == 'confirmed';
      }).toList();
    } else if (_selectedFilter == 'past') {
      return reservations.where((r) {
        final departureTime = DateTime.parse(r['departure_time']);
        return departureTime.isBefore(DateTime.now());
      }).toList();
    } else {
      return reservations.where((r) => r['status'] == _selectedFilter).toList();
    }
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

  String _getStatusLabel(String status) {
    switch (status) {
      case 'confirmed':
        return 'Confirmée';
      case 'pending':
        return 'En attente';
      case 'cancelled':
        return 'Annulée';
      case 'completed':
        return 'Terminée';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredReservations = _getFilteredReservations();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Réservations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReservations,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', 'Toutes'),
                  const SizedBox(width: 8),
                  _buildFilterChip('upcoming', 'À venir'),
                  const SizedBox(width: 8),
                  _buildFilterChip('past', 'Passées'),
                  const SizedBox(width: 8),
                  _buildFilterChip('confirmed', 'Confirmées'),
                  const SizedBox(width: 8),
                  _buildFilterChip('cancelled', 'Annulées'),
                ],
              ),
            ),
          ),

          // Statistiques
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[50]!, Colors.blue[100]!],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard(
                  value: _clientProvider.myReservations.length.toString(),
                  label: 'Total',
                  icon: Icons.confirmation_number,
                ),
                _buildStatCard(
                  value: _clientProvider.myReservations
                      .where((r) => r['status'] == 'confirmed')
                      .length
                      .toString(),
                  label: 'Actives',
                  icon: Icons.check_circle,
                ),
                _buildStatCard(
                  value: _clientProvider.myReservations
                      .where((r) => r['status'] == 'cancelled')
                      .length
                      .toString(),
                  label: 'Annulées',
                  icon: Icons.cancel,
                ),
              ],
            ),
          ),

          // Liste des réservations
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredReservations.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
              onRefresh: _loadReservations,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredReservations.length,
                itemBuilder: (context, index) {
                  final reservation = filteredReservations[index];
                  return ReservationCard(
                    reservation: reservation,
                    onTap: () => _showReservationDetails(reservation),
                    onCancel: reservation['status'] == 'confirmed'
                        ? () => _showCancelDialog(
                      reservation['id'],
                      reservation['reservation_code'],
                    )
                        : null,
                    statusColor: _getStatusColor(reservation['status']),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    return FilterChip(
      selected: _selectedFilter == value,
      onSelected: (selected) {
        setState(() => _selectedFilter = value);
      },
      label: Text(label),
      backgroundColor: Colors.white,
      selectedColor: Colors.blue,
      labelStyle: TextStyle(
        color: _selectedFilter == value ? Colors.white : Colors.black,
      ),
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required IconData icon,
  }) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: Colors.blue.withOpacity(0.2),
          child: Icon(icon, color: Colors.blue),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.confirmation_number,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 20),
          const Text(
            'Aucune réservation',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _selectedFilter == 'all'
                ? 'Vous n\'avez pas encore de réservation'
                : 'Aucune réservation ${_selectedFilter == 'upcoming' ? 'à venir' : _selectedFilter == 'past' ? 'passée' : 'avec ce statut'}',
            style: const TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Naviguer vers la page d'accueil pour rechercher des trajets
              Navigator.pop(context);
            },
            child: const Text('Rechercher un trajet'),
          ),
        ],
      ),
    );
  }
}

class ReservationCard extends StatelessWidget {
  final Map<String, dynamic> reservation;
  final VoidCallback onTap;
  final VoidCallback? onCancel;
  final Color statusColor;

  const ReservationCard({
    super.key,
    required this.reservation,
    required this.onTap,
    this.onCancel,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    final departureTime = DateTime.parse(reservation['departure_time']);
    final arrivalTime = DateTime.parse(reservation['estimated_arrival_time']);
    final delayMinutes = reservation['delay_minutes'] ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // En-tête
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      _getStatusLabel(reservation['status']),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Informations trajet
              Row(
                children: [
                  const Icon(Icons.route, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${reservation['departure_station']} → ${reservation['arrival_station']}',
                      style: const TextStyle(fontSize: 16),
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
                    DateFormat('EEEE d MMMM', 'fr_FR').format(departureTime),
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.schedule, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    '${DateFormat('HH:mm').format(departureTime)} - ${DateFormat('HH:mm').format(arrivalTime)}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Informations supplémentaires
              Row(
                children: [
                  const Icon(Icons.directions_bus, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    'Bus ${reservation['bus_number']}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.event_seat, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    'Siège ${reservation['seat_number']}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),

              if (delayMinutes > 0) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 16, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text(
                      'Retard: $delayMinutes minutes',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.orange,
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
                  if (onCancel != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCancel,
                        icon: const Icon(Icons.cancel, size: 16),
                        label: const Text('Annuler'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  if (onCancel != null) const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onTap,
                      icon: const Icon(Icons.visibility, size: 16),
                      label: const Text('Détails'),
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

  String _getStatusLabel(String status) {
    switch (status) {
      case 'confirmed':
        return 'Confirmée';
      case 'pending':
        return 'En attente';
      case 'cancelled':
        return 'Annulée';
      case 'completed':
        return 'Terminée';
      default:
        return status;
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
    final delayMinutes = reservation['delay_minutes'] ?? 0;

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

              // Code QR ou code
              Center(
                child: Column(
                  children: [
                    Container(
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
                    const SizedBox(height: 8),
                    const Text(
                      'Présentez ce code à l\'embarquement',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Informations trajet
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informations du voyage',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        icon: Icons.directions_bus,
                        label: 'Compagnie:',
                        value: reservation['company_name'],
                      ),
                      _buildInfoRow(
                        icon: Icons.route,
                        label: 'Trajet:',
                        value:
                        '${reservation['departure_station']} → ${reservation['arrival_station']}',
                      ),
                      _buildInfoRow(
                        icon: Icons.calendar_today,
                        label: 'Date:',
                        value: DateFormat('EEEE d MMMM yyyy', 'fr_FR')
                            .format(departureTime),
                      ),
                      _buildInfoRow(
                        icon: Icons.schedule,
                        label: 'Heures:',
                        value:
                        '${DateFormat('HH:mm').format(departureTime)} - ${DateFormat('HH:mm').format(arrivalTime)}',
                      ),
                      _buildInfoRow(
                        icon: Icons.directions_bus,
                        label: 'Bus:',
                        value: '${reservation['bus_number']} - Siège ${reservation['seat_number']}',
                      ),
                      if (delayMinutes > 0)
                        _buildInfoRow(
                          icon: Icons.schedule,
                          label: 'Retard:',
                          value: '$delayMinutes minutes',
                          isWarning: true,
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Informations réservation
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informations de réservation',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        icon: Icons.confirmation_number,
                        label: 'Statut:',
                        value: _getStatusLabel(reservation['status']),
                        valueColor: _getStatusColor(reservation['status']),
                      ),
                      _buildInfoRow(
                        icon: Icons.payments,
                        label: 'Paiement:',
                        value: reservation['payment_status'] == 'paid'
                            ? 'Payé (${_getPaymentMethodLabel(reservation['payment_method'])})'
                            : 'En attente',
                        valueColor: reservation['payment_status'] == 'paid'
                            ? Colors.green
                            : Colors.orange,
                      ),
                      _buildInfoRow(
                        icon: Icons.attach_money,
                        label: 'Montant:',
                        value: '${reservation['total_amount']} MAD',
                        valueColor: Colors.green,
                      ),
                      _buildInfoRow(
                        icon: Icons.date_range,
                        label: 'Réservé le:',
                        value: DateFormat('dd/MM/yyyy HH:mm').format(reservationDate),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Implémenter le téléchargement/partage
                    },
                    icon: const Icon(Icons.download),
                    label: const Text('Télécharger le billet'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Implémenter le partage
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('Partager'),
                  ),
                  const SizedBox(height: 12),
                  if (reservation['status'] == 'confirmed')
                    OutlinedButton.icon(
                      onPressed: () {
                        // TODO: Implémenter le support
                      },
                      icon: const Icon(Icons.help),
                      label: const Text('Aide & Support'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool isWarning = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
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
                  style: TextStyle(
                    fontSize: 16,
                    color: valueColor ??
                        (isWarning ? Colors.orange : Colors.black),
                    fontWeight: isWarning ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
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

  String _getStatusLabel(String status) {
    switch (status) {
      case 'confirmed':
        return 'Confirmée';
      case 'pending':
        return 'En attente';
      case 'cancelled':
        return 'Annulée';
      case 'completed':
        return 'Terminée';
      default:
        return status;
    }
  }

  String _getPaymentMethodLabel(String method) {
    switch (method) {
      case 'cash':
        return 'Espèces';
      case 'card':
        return 'Carte bancaire';
      case 'mobile':
        return 'Paiement mobile';
      default:
        return method;
    }
  }
}