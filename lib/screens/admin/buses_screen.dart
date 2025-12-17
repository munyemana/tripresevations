import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';

class BusesScreen extends StatefulWidget {
  const BusesScreen({super.key});

  @override
  _BusesScreenState createState() => _BusesScreenState();
}

class _BusesScreenState extends State<BusesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'all';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBuses();
    });
  }

  Future<void> _loadBuses() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    final adminProvider = context.read<AdminProvider>();

    await adminProvider.loadBuses(
      status: _selectedStatus,
      search: _searchController.text,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);
  }


  void _showBusForm({Map<String, dynamic>? bus}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => BusFormSheet(
        bus: bus,
        onSave: () {
          _loadBuses();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _confirmDeleteBus(int busId, String busNumber) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer le bus $busNumber ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final adminProvider = context.read<AdminProvider>();
              final result = await adminProvider.deleteBus(busId);

              if (!result['success']) {
                // Afficher un message d'erreur
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('❌ ${result['error']}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final adminProvider = context.watch<AdminProvider>();
    final buses = adminProvider.buses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Bus'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showBusForm(),
            tooltip: 'Ajouter un bus',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBuses,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres et recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Rechercher un bus',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _loadBuses();
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  onChanged: (value) => _loadBuses(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      'Filtrer par statut:',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedStatus,
                          items: const [
                            DropdownMenuItem(
                              value: 'all',
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('Tous les bus'),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'active',
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('Actifs'),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'maintenance',
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('En maintenance'),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'inactive',
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('Inactifs'),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedStatus = value;
                              });
                              _loadBuses();
                            }
                          },
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          icon: const Icon(Icons.arrow_drop_down),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Liste des bus
          Expanded(
            child: _isLoading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : buses.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_bus,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Aucun bus trouvé',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_selectedStatus != 'all' ||
                      _searchController.text.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _selectedStatus = 'all';
                        });
                        _loadBuses();
                      },
                      child: const Text('Réinitialiser les filtres'),
                    ),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: _loadBuses,
              child: ListView.builder(
                itemCount: buses.length,
                itemBuilder: (context, index) {
                  final bus = buses[index];
                  return BusCard(
                    bus: bus,
                    onEdit: () => _showBusForm(bus: bus),
                    onDelete: () =>
                        _confirmDeleteBus(bus['id'], bus['bus_number']),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBusForm(),
        child: const Icon(Icons.add),
        tooltip: 'Ajouter un nouveau bus',
      ),
    );
  }
}

class BusCard extends StatelessWidget {
  final Map<String, dynamic> bus;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const BusCard({
    super.key,
    required this.bus,
    required this.onEdit,
    required this.onDelete,
  });

  Color getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'maintenance':
        return Colors.orange;
      case 'inactive':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText(String status) {
    switch (status) {
      case 'active':
        return 'Actif';
      case 'maintenance':
        return 'Maintenance';
      case 'inactive':
        return 'Inactif';
      default:
        return 'Inconnu';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                      Row(
                        children: [
                          Icon(
                            Icons.directions_bus,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Bus ${bus['bus_number']}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bus['plate_number'],
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(bus['status']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: getStatusColor(bus['status']),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    getStatusText(bus['status']),
                    style: TextStyle(
                      color: getStatusColor(bus['status']),
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _buildInfoItem(
                  icon: Icons.business,
                  label: '${bus['brand'] ?? 'N/A'} ${bus['model'] ?? ''}',
                ),
                _buildInfoItem(
                  icon: Icons.calendar_today,
                  label: bus['year']?.toString() ?? 'N/A',
                ),
                _buildInfoItem(
                  icon: Icons.people,
                  label: '${bus['capacity']} places',
                ),
                if (bus['amenities'] != null && bus['amenities'].isNotEmpty)
                  _buildInfoItem(
                    icon: Icons.emoji_transportation,
                    label: 'Équipé',
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    value: bus['total_trips']?.toString() ?? '0',
                    label: 'Trajets',
                    color: Colors.blue,
                  ),
                  _buildStatItem(
                    value: bus['total_reservations']?.toString() ?? '0',
                    label: 'Réservations',
                    color: Colors.green,
                  ),
                  _buildStatItem(
                    value: bus['occupancy_rate'] != null
                        ? '${bus['occupancy_rate']}%'
                        : '0%',
                    label: 'Taux occupation',
                    color: Colors.purple,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Modifier'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    side: const BorderSide(color: Colors.blue),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, size: 18),
                  label: const Text('Supprimer'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({required IconData icon, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}

class BusFormSheet extends StatefulWidget {
  final Map<String, dynamic>? bus;
  final VoidCallback onSave;

  const BusFormSheet({super.key, this.bus, required this.onSave});

  @override
  _BusFormSheetState createState() => _BusFormSheetState();
}

class _BusFormSheetState extends State<BusFormSheet> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _busNumberController = TextEditingController();
  final TextEditingController _plateNumberController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _amenitiesController = TextEditingController();

  String _selectedStatus = 'active';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.bus != null) {
      _busNumberController.text = widget.bus!['bus_number'];
      _plateNumberController.text = widget.bus!['plate_number'];
      _brandController.text = widget.bus!['brand'] ?? '';
      _modelController.text = widget.bus!['model'] ?? '';
      _yearController.text = widget.bus!['year']?.toString() ?? '';
      _capacityController.text = widget.bus!['capacity'].toString();
      _amenitiesController.text = widget.bus!['amenities'] ?? '';
      _selectedStatus = widget.bus!['status'];
    }
  }

  @override
  void dispose() {
    _busNumberController.dispose();
    _plateNumberController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _capacityController.dispose();
    _amenitiesController.dispose();
    super.dispose();
  }

  Future<void> _saveBus() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final busData = {
      if (widget.bus != null) 'id': widget.bus!['id'],
      'bus_number': _busNumberController.text,
      'plate_number': _plateNumberController.text,
      'brand': _brandController.text.isNotEmpty ? _brandController.text : null,
      'model': _modelController.text.isNotEmpty ? _modelController.text : null,
      'year': _yearController.text.isNotEmpty ? int.tryParse(_yearController.text) : null,
      'capacity': int.parse(_capacityController.text),
      'amenities': _amenitiesController.text.isNotEmpty ? _amenitiesController.text : null,
      'status': _selectedStatus,
    };

    try {
      final adminProvider = context.read<AdminProvider>();
      Map<String, dynamic> result;

      if (widget.bus != null) {
        result = await adminProvider.updateBus(busData);
      } else {
        result = await adminProvider.createBus(busData);
      }

      if (result['success']) {
        widget.onSave();
        if (!mounted) return;

        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.bus != null
                  ? '✅ Bus mis à jour avec succès'
                  : '✅ Bus créé avec succès',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        // Afficher l'erreur retournée par l'API
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ ${result['error']}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Erreur: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.bus != null ? 'Modifier le bus' : 'Nouveau bus',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                        tooltip: 'Fermer',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Numéro de bus
                  TextFormField(
                    controller: _busNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Numéro de bus *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.numbers),
                      hintText: 'Ex: BUS001',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ce champ est obligatoire';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Immatriculation
                  TextFormField(
                    controller: _plateNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Plaque d\'immatriculation *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.car_rental),
                      hintText: 'Ex: ABC-123',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ce champ est obligatoire';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Marque et modèle
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _brandController,
                          decoration: const InputDecoration(
                            labelText: 'Marque',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.business),
                            hintText: 'Ex: Mercedes',
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _modelController,
                          decoration: const InputDecoration(
                            labelText: 'Modèle',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.directions_car),
                            hintText: 'Ex: Sprinter',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Année et capacité
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _yearController,
                          decoration: const InputDecoration(
                            labelText: 'Année',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                            hintText: 'Ex: 2023',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _capacityController,
                          decoration: const InputDecoration(
                            labelText: 'Capacité *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.people),
                            hintText: 'Ex: 50',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Ce champ est obligatoire';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Veuillez entrer un nombre valide';
                            }
                            if (int.parse(value) <= 0) {
                              return 'La capacité doit être positive';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Équipements
                  TextFormField(
                    controller: _amenitiesController,
                    decoration: const InputDecoration(
                      labelText: 'Équipements',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.emoji_transportation),
                      hintText: 'Ex: WiFi, Climatisation, Toilettes',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),

                  // Statut
                  DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Statut du bus',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.circle),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'active',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green, size: 20),
                            SizedBox(width: 8),
                            Text('Actif'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'maintenance',
                        child: Row(
                          children: [
                            Icon(Icons.build, color: Colors.orange, size: 20),
                            SizedBox(width: 8),
                            Text('Maintenance'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'inactive',
                        child: Row(
                          children: [
                            Icon(Icons.cancel, color: Colors.red, size: 20),
                            SizedBox(width: 8),
                            Text('Inactif'),
                          ],
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedStatus = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 32),

                  // Boutons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: Colors.grey[300]!),
                          ),
                          child: const Text(
                            'Annuler',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveBus,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : Text(
                            widget.bus != null ? 'Mettre à jour' : 'Créer le bus',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}