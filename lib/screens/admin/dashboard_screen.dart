import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/admin_provider.dart';
import '../client/profile_screen.dart';
import 'buses_screen.dart';
import 'trips_screen.dart';
import 'reservations_screen.dart';
import 'alerts_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  _AdminDashboardScreenState createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminProvider _adminProvider = AdminProvider();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    await _adminProvider.loadDashboardStats();
    setState(() => _isLoading = false);
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              _performLogout(context);
            },
            child: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _performLogout(BuildContext context) {
    // Clear any stored authentication data
    // For example: await AuthService.logout();

    // Navigate to login screen and clear all routes
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login', // Replace with your login route
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = _adminProvider.dashboardStats;
    final todayTrips = _adminProvider.todayTrips;
    final recentReservations = _adminProvider.recentReservations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
            tooltip: 'Actualiser',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _showLogoutDialog(context);
              } else if (value == 'profile') {
                // Navigate to profile screen
                 Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen()));
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person, size: 20),
                    SizedBox(width: 8),
                    Text('Mon profil'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings, size: 20),
                    SizedBox(width: 8),
                    Text('Paramètres'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Déconnexion', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Administrateur',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'admin@example.com',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Tableau de bord'),
              onTap: () {
                Navigator.pop(context); // Close drawer
              },
              selected: true,
            ),
            ListTile(
              leading: const Icon(Icons.directions_bus),
              title: const Text('Bus'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const BusesScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.route),
              title: const Text('Trajets'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TripsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.confirmation_number),
              title: const Text('Réservations'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ReservationsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Alertes'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AlertsScreen()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Paramètres'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to settings screen
              },
            ),
            ListTile(
              leading: const Icon(Icons.help),
              title: const Text('Aide'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to help screen
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showLogoutDialog(context);
              },
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Statistiques
              const Text(
                'Statistiques',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // STATS CARDS - ADD childAspectRatio HERE
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                ///childAspectRatio: 1.3, // ADD THIS LINE
                children: [
                  _buildStatCard(
                    title: 'Bus',
                    value: (stats['buses']?['total_buses'] ?? 0).toString(),
                    subtitle: '${stats['buses']?['active_buses'] ?? 0} actifs',
                    icon: Icons.directions_bus,
                    color: Colors.blue,
                  ),
                  _buildStatCard(
                    title: 'Trajets Aujourd\'hui',
                    value: (stats['trips_today']?['total_trips'] ?? 0).toString(),
                    subtitle: '${stats['trips_today']?['scheduled_trips'] ?? 0} programmés',
                    icon: Icons.route,
                    color: Colors.green,
                  ),
                  _buildStatCard(
                    title: 'Réservations Aujourd\'hui',
                    value: (stats['reservations_today']?['total_reservations'] ?? 0).toString(),
                    subtitle: '${stats['reservations_today']?['confirmed_reservations'] ?? 0} confirmées',
                    icon: Icons.confirmation_number,
                    color: Colors.orange,
                  ),
                  _buildStatCard(
                    title: 'Retards',
                    value: '${stats['trips_today']?['avg_delay']?.toInt() ?? 0} min',
                    subtitle: '${stats['trips_today']?['delayed_trips'] ?? 0} trajets',
                    icon: Icons.schedule,
                    color: Colors.red,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Trajets aujourd'hui
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Trajets aujourd\'hui',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TripsScreen(),
                        ),
                      );
                    },
                    child: const Text('Voir tout'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (todayTrips.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text('Aucun trajet aujourd\'hui'),
                    ),
                  ),
                )
              else
                ...todayTrips.take(3).map((trip) => _buildTripCard(trip)),

              const SizedBox(height: 24),

              // Réservations récentes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Réservations récentes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ReservationsScreen(),
                        ),
                      );
                    },
                    child: const Text('Voir tout'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (recentReservations.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text('Aucune réservation récente'),
                    ),
                  ),
                )
              else
                ...recentReservations.take(3).map((reservation) => _buildReservationCard(reservation)),

              const SizedBox(height: 24),

              // Actions rapides - ADD childAspectRatio HERE
              const Text(
                'Actions rapides',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.9, // ADD THIS LINE
                children: [
                  _buildQuickAction(
                    icon: Icons.add,
                    label: 'Nouveau trajet',
                    onTap: () {
                      // TODO: Naviguer vers création trajet
                    },
                    color: Colors.blue,
                  ),
                  _buildQuickAction(
                    icon: Icons.notifications_active,
                    label: 'Envoyer alerte',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AlertsScreen(),
                        ),
                      );
                    },
                    color: Colors.orange,
                  ),
                  _buildQuickAction(
                    icon: Icons.bar_chart,
                    label: 'Rapports',
                    onTap: () {
                      // TODO: Naviguer vers rapports
                    },
                    color: Colors.green,
                  ),
                  _buildQuickAction(
                    icon: Icons.directions_bus,
                    label: 'Gérer bus',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BusesScreen(),
                        ),
                      );
                    },
                    color: Colors.purple,
                  ),
                  _buildQuickAction(
                    icon: Icons.schedule,
                    label: 'Horaires',
                    onTap: () {
                      // TODO: Naviguer vers horaires
                    },
                    color: Colors.teal,
                  ),
                  _buildQuickAction(
                    icon: Icons.people,
                    label: 'Clients',
                    onTap: () {
                      // TODO: Naviguer vers clients
                    },
                    color: Colors.indigo,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      // Floating Action Button for quick logout (optional)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showLogoutDialog(context),
        icon: const Icon(Icons.logout),
        label: const Text('Déconnexion'),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              radius: 22, // Good size
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripCard(Map<String, dynamic> trip) {
    final departureTime = DateTime.parse(trip['departure_time']);
    final arrivalTime = DateTime.parse(trip['estimated_arrival_time']);
    final status = trip['status'];
    final bookedSeats = trip['booked_seats'] ?? 0;
    final capacity = trip['capacity'];

    Color statusColor = Colors.grey;
    String statusText = 'Programmé';

    switch(status) {
      case 'boarding':
        statusColor = Colors.orange;
        statusText = 'Embarquement';
        break;
      case 'departed':
        statusColor = Colors.blue;
        statusText = 'Départ';
        break;
      case 'arrived':
        statusColor = Colors.green;
        statusText = 'Arrivé';
        break;
      case 'delayed':
        statusColor = Colors.red;
        statusText = 'Retardé';
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusText = 'Annulé';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${trip['departure_station']} → ${trip['arrival_station']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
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
                ),
                Chip(
                  label: Text(
                    statusText,
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.directions_bus, size: 16),
                const SizedBox(width: 4),
                Text(
                  'Bus ${trip['bus_number']}',
                  style: const TextStyle(fontSize: 14),
                ),
                const Spacer(),
                const Icon(Icons.people, size: 16),
                const SizedBox(width: 4),
                Text(
                  '$bookedSeats/$capacity places',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            if (trip['delay_minutes'] > 0) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 16, color: Colors.red),
                  const SizedBox(width: 4),
                  Text(
                    'Retard: ${trip['delay_minutes']} min',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReservationCard(Map<String, dynamic> reservation) {
    final reservationDate = DateTime.parse(reservation['reservation_date']);
    final departureTime = DateTime.parse(reservation['departure_time']);
    final status = reservation['status'];
    final paymentStatus = reservation['payment_status'];

    Color statusColor = Colors.green;
    String statusText = 'Confirmée';

    if (status == 'cancelled') {
      statusColor = Colors.red;
      statusText = 'Annulée';
    } else if (status == 'pending') {
      statusColor = Colors.orange;
      statusText = 'En attente';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Code: ${reservation['reservation_code']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Chip(
                  label: Text(
                    statusText,
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${reservation['first_name']} ${reservation['last_name']}',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              '${reservation['departure_station']} → ${reservation['arrival_station']}',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(departureTime),
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  '${reservation['seat_number']}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${reservation['total_amount']} MAD',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                Text(
                  paymentStatus == 'paid' ? 'Payé' : 'En attente',
                  style: TextStyle(
                    fontSize: 14,
                    color: paymentStatus == 'paid' ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.2),
                radius: 24,
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}