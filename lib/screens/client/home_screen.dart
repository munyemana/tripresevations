import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/client_provider.dart';
import 'search_trips_screen.dart';
import 'my_reservations_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  _ClientHomeScreenState createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  int _selectedIndex = 0;
  final ClientProvider _clientProvider = ClientProvider();

  // Pages du client
  final List<Widget> _pages = [
    const ClientDashboardPage(),
    const MyReservationsScreen(),
    const NotificationsScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _clientProvider.loadUserData();
    await _clientProvider.loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 0
          ? _buildHomeAppBar()
          : AppBar(
        title: Text(_getAppBarTitle()),
        actions: _selectedIndex == 2 ? [_buildNotificationsAction()] : null,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          if (index == 2) {
            _clientProvider.loadNotifications();
          }
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number),
            label: 'Mes réservations',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
      ),
    );
  }

  AppBar _buildHomeAppBar() {
    return AppBar(
      title: const Text('Réservation Bus'),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: () {
            setState(() => _selectedIndex = 2);
          },
        ),
      ],
    );
  }

  Widget _buildNotificationsAction() {
    return Consumer<ClientProvider>(
      builder: (context, provider, child) {
        if (provider.unreadNotificationsCount > 0) {
          return Badge(
            label: Text(provider.unreadNotificationsCount.toString()),
            child: IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () {},
            ),
          );
        }
        return IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: () {},
        );
      },
    );
  }

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0: return 'Accueil';
      case 1: return 'Mes réservations';
      case 2: return 'Notifications';
      case 3: return 'Mon profil';
      default: return 'Accueil';
    }
  }
}

class ClientDashboardPage extends StatefulWidget {
  const ClientDashboardPage({super.key});

  @override
  _ClientDashboardPageState createState() => _ClientDashboardPageState();
}

class _ClientDashboardPageState extends State<ClientDashboardPage> {
  final ClientProvider _clientProvider = ClientProvider();
  DateTime _selectedDate = DateTime.now();
  int? _selectedDepartureCityId;
  int? _selectedArrivalCityId;
  int? _selectedDepartureStationId;
  int? _selectedArrivalStationId;
  List<dynamic> _cities = [];
  List<dynamic> _departureStations = [];
  List<dynamic> _arrivalStations = [];
  bool _isLoadingCities = false;

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  Future<void> _loadCities() async {
    setState(() => _isLoadingCities = true);
    try {
      final cities = await _clientProvider.getCities();
      print(cities);
      setState(() => _cities = cities);
    } catch (e) {
      // Gérer l'erreur
    } finally {
      setState(() => _isLoadingCities = false);
    }
  }

  Future<void> _loadStations(int cityId, bool isDeparture) async {
    try {
      final stations = await _clientProvider.getStations(cityId);
      if (isDeparture) {
        setState(() => _departureStations = stations);
      } else {
        setState(() => _arrivalStations = stations);
      }
    } catch (e) {
      // Gérer l'erreur
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  void _swapCities() {
    setState(() {
      final tempCityId = _selectedDepartureCityId;
      final tempStationId = _selectedDepartureStationId;
      final tempStations = _departureStations;

      _selectedDepartureCityId = _selectedArrivalCityId;
      _selectedDepartureStationId = _selectedArrivalStationId;
      _departureStations = _arrivalStations;

      _selectedArrivalCityId = tempCityId;
      _selectedArrivalStationId = tempStationId;
      _arrivalStations = tempStations;
    });
  }

  void _searchTrips() {
    if (_selectedDepartureStationId == null || _selectedArrivalStationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner les gares de départ et d\'arrivée')),
      );
      return;
    }

    if (_selectedDepartureStationId == _selectedArrivalStationId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Les gares de départ et d\'arrivée doivent être différentes')),
      );
      return;
    }

    // Format the date manually instead of using DateFormat
    final year = _selectedDate.year;
    final month = _selectedDate.month.toString().padLeft(2, '0');
    final day = _selectedDate.day.toString().padLeft(2, '0');
    final formattedDate = '$year-$month-$day';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchTripsScreen(
          departureStationId: _selectedDepartureStationId!,
          arrivalStationId: _selectedArrivalStationId!,
          departureDate: formattedDate,
        ),
      ),
    );
  }

  // Helper method to format date in French
  String _formatFrenchDate(DateTime date) {
    final List<String> days = [
      'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
    ];

    final List<String> months = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
    ];

    final dayName = days[date.weekday - 1];
    final day = date.day;
    final monthName = months[date.month - 1];
    final year = date.year;

    return '$dayName $day $monthName $year';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // En-tête
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Réservez votre voyage',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Trouvez et réservez votre trajet en quelques clics',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Formulaire de recherche
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Ville de départ
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ville de départ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        value: _selectedDepartureCityId,
                        decoration: InputDecoration(
                          hintText: 'Sélectionnez une ville',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.location_on),
                        ),
                        items: _cities.map((city) {
                          return DropdownMenuItem<int>(
                            value: city['id'],
                            child: Text(city['name']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedDepartureCityId = value;
                            _selectedDepartureStationId = null;
                          });
                          if (value != null) {
                            _loadStations(value, true);
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Gare de départ
                  if (_selectedDepartureCityId != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Gare de départ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          value: _selectedDepartureStationId,
                          decoration: InputDecoration(
                            hintText: 'Sélectionnez une gare',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            prefixIcon: const Icon(Icons.directions_bus),
                          ),
                          items: _departureStations.map((station) {
                            return DropdownMenuItem<int>(
                              value: station['id'],
                              child: Text(station['name']),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedDepartureStationId = value);
                          },
                        ),
                      ],
                    ),

                  const SizedBox(height: 24),

                  // Bouton d'échange
                  Center(
                    child: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: const Icon(
                          Icons.swap_vert,
                          color: Colors.blue,
                          size: 30,
                        ),
                      ),
                      onPressed: _swapCities,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Ville d'arrivée
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ville d\'arrivée',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        value: _selectedArrivalCityId,
                        decoration: InputDecoration(
                          hintText: 'Sélectionnez une ville',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.location_on),
                        ),
                        items: _cities.map((city) {
                          return DropdownMenuItem<int>(
                            value: city['id'],
                            child: Text(city['name']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedArrivalCityId = value;
                            _selectedArrivalStationId = null;
                          });
                          if (value != null) {
                            _loadStations(value, false);
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Gare d'arrivée
                  if (_selectedArrivalCityId != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Gare d\'arrivée',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          value: _selectedArrivalStationId,
                          decoration: InputDecoration(
                            hintText: 'Sélectionnez une gare',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            prefixIcon: const Icon(Icons.directions_bus),
                          ),
                          items: _arrivalStations.map((station) {
                            return DropdownMenuItem<int>(
                              value: station['id'],
                              child: Text(station['name']),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedArrivalStationId = value);
                          },
                        ),
                      ],
                    ),

                  const SizedBox(height: 24),

                  // Date de départ
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Date de départ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () => _selectDate(context),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, color: Colors.blue),
                              const SizedBox(width: 12),
                              Text(
                                _formatFrenchDate(_selectedDate), // Using our helper function
                                style: const TextStyle(fontSize: 16),
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Bouton de recherche
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _searchTrips,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Rechercher des trajets',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Services proposés
          const Text(
            'Nos services',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
            children: [
              _buildServiceCard(
                icon: Icons.schedule,
                title: 'Horaires précis',
                description: 'Des départs ponctuels',
                color: Colors.blue,
              ),
              _buildServiceCard(
                icon: Icons.confirmation_number,
                title: 'Réservation facile',
                description: 'En quelques clics',
                color: Colors.green,
              ),
              _buildServiceCard(
                icon: Icons.notifications,
                title: 'Alertes en temps réel',
                description: 'Notifications des retards',
                color: Colors.orange,
              ),
              _buildServiceCard(
                icon: Icons.credit_card,
                title: 'Paiement sécurisé',
                description: 'Multiple méthodes de paiement',
                color: Colors.purple,
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Promotions (exemple)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[800]!, Colors.blue[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_offer, color: Colors.white, size: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Promotion spéciale',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Jusqu\'à -20% sur vos prochains voyages',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward, color: Colors.white),
                  onPressed: () {
                    // TODO: Naviguer vers les promotions
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildServiceCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12), // Reduced padding
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              radius: 20, // Reduced radius
              child: Icon(icon, color: color, size: 24), // Reduced icon size
            ),
            const SizedBox(height: 8), // Reduced spacing
            Flexible( // Added Flexible widget
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12, // Reduced font size
                ),
                textAlign: TextAlign.center,
                maxLines: 2, // Limit to 2 lines
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2), // Reduced spacing
            Flexible( // Added Flexible widget
              child: Text(
                description,
                style: const TextStyle(
                  fontSize: 10, // Reduced font size
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
                maxLines: 2, // Limit to 2 lines
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}