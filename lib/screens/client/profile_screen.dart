import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/client_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ClientProvider _clientProvider = ClientProvider();
  // REMOVED: final AuthProvider _authProvider = AuthProvider();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cinController = TextEditingController();

  DateTime? _selectedDateOfBirth;
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    await _clientProvider.loadUserData();

    final userData = _clientProvider.userData;
    if (userData != null) {
      _firstNameController.text = userData['first_name'] ?? '';
      _lastNameController.text = userData['last_name'] ?? '';
      _phoneController.text = userData['phone'] ?? '';
      _emailController.text = userData['email'] ?? '';
      _addressController.text = userData['address'] ?? '';
      _cinController.text = userData['cin'] ?? '';

      if (userData['date_of_birth'] != null) {
        _selectedDateOfBirth = DateTime.parse(userData['date_of_birth']);
      }
    }

    setState(() => _isLoading = false);
  }

  Future<void> _selectDateOfBirth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateOfBirth ?? DateTime(1990, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDateOfBirth) {
      setState(() => _selectedDateOfBirth = picked);
    }
  }

  Future<void> _updateProfile() async {
    if (!_validateForm()) return;

    setState(() => _isLoading = true);

    try {
      // TODO: Implémenter la mise à jour du profil via API
      await Future.delayed(const Duration(seconds: 1)); // Simulation

      setState(() {
        _isEditing = false;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour avec succès')),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  bool _validateForm() {
    if (_firstNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le prénom est requis')),
      );
      return false;
    }

    if (_lastNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le nom est requis')),
      );
      return false;
    }

    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le téléphone est requis')),
      );
      return false;
    }

    if (_cinController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le CIN est requis')),
      );
      return false;
    }

    return true;
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              // Le AuthWrapper dans main.dart va automatiquement rediriger vers l'écran de login
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le compte'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer votre compte ? '
              'Cette action est irréversible et supprimera toutes vos données.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              // TODO: Implémenter la suppression du compte
              // await authProvider.deleteAccount();
              await authProvider.logout(); // Temporairement déconnecter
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

  Widget _buildProfileHeader() {
    final userData = _clientProvider.userData;
    final initials = userData != null
        ? '${userData['first_name']?[0] ?? ''}${userData['last_name']?[0] ?? ''}'.toUpperCase()
        : '';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[700]!, Colors.blue[500]!],
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: Text(
              initials,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            userData != null
                ? '${userData['first_name'] ?? ''} ${userData['last_name'] ?? ''}'
                : 'Utilisateur',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            userData?['email'] ?? '',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 16),
          if (!_isEditing)
            ElevatedButton.icon(
              onPressed: () => setState(() => _isEditing = true),
              icon: const Icon(Icons.edit),
              label: const Text('Modifier le profil'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileForm() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Informations personnelles
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informations personnelles',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildFormField(
                    controller: _firstNameController,
                    label: 'Prénom',
                    icon: Icons.person,
                    enabled: _isEditing,
                  ),
                  _buildFormField(
                    controller: _lastNameController,
                    label: 'Nom',
                    icon: Icons.person_outline,
                    enabled: _isEditing,
                  ),
                  _buildFormField(
                    controller: _cinController,
                    label: 'CIN',
                    icon: Icons.badge,
                    enabled: _isEditing,
                  ),
                  _buildDateField(
                    label: 'Date de naissance',
                    date: _selectedDateOfBirth,
                    onTap: _isEditing ? () => _selectDateOfBirth(context) : null,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Coordonnées
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Coordonnées',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildFormField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email,
                    enabled: false, // Email non modifiable
                  ),
                  _buildFormField(
                    controller: _phoneController,
                    label: 'Téléphone',
                    icon: Icons.phone,
                    enabled: _isEditing,
                  ),
                  _buildFormField(
                    controller: _addressController,
                    label: 'Adresse',
                    icon: Icons.home,
                    enabled: _isEditing,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Boutons d'action
          if (_isEditing)
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _updateProfile,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Enregistrer les modifications'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _isEditing = false;
                        _loadUserData(); // Recharger les données originales
                      });
                    },
                    child: const Text('Annuler'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool enabled = true,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
          filled: !enabled,
          fillColor: !enabled ? Colors.grey[100] : null,
        ),
        enabled: enabled,
        maxLines: maxLines,
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.calendar_today),
            border: const OutlineInputBorder(),
            filled: onTap == null,
            fillColor: onTap == null ? Colors.grey[100] : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                date != null
                    ? '${date.day}/${date.month}/${date.year}'
                    : 'Non spécifiée',
                style: TextStyle(
                  color: onTap == null ? Colors.grey[600] : Colors.black,
                ),
              ),
              if (onTap != null) const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.notifications, color: Colors.blue),
            title: const Text('Notifications'),
            trailing: Switch(
              value: true,
              onChanged: (value) {
                // TODO: Gérer les préférences de notification
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.language, color: Colors.green),
            title: const Text('Langue'),
            trailing: const Text('Français'),
            onTap: () {
              // TODO: Changer la langue
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.security, color: Colors.orange),
            title: const Text('Sécurité'),
            onTap: () {
              // TODO: Naviguer vers les paramètres de sécurité
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.help, color: Colors.purple),
            title: const Text('Aide & Support'),
            onTap: () {
              // TODO: Naviguer vers l'aide
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDangerZone(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      color: Colors.red[50],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Zone de danger',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Déconnexion'),
            onTap: () => _showLogoutDialog(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Supprimer mon compte'),
            onTap: () => _showDeleteAccountDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    final reservations = _clientProvider.myReservations;
    final upcomingTrips = reservations.where((r) {
      final departureTime = DateTime.parse(r['departure_time']);
      return departureTime.isAfter(DateTime.now()) && r['status'] == 'confirmed';
    }).length;

    final completedTrips = reservations.where((r) {
      final departureTime = DateTime.parse(r['departure_time']);
      return departureTime.isBefore(DateTime.now()) && r['status'] == 'completed';
    }).length;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            value: reservations.length.toString(),
            label: 'Total voyages',
            icon: Icons.confirmation_number,
            color: Colors.blue,
          ),
          _buildStatItem(
            value: upcomingTrips.toString(),
            label: 'À venir',
            icon: Icons.schedule,
            color: Colors.green,
          ),
          _buildStatItem(
            value: completedTrips.toString(),
            label: 'Terminés',
            icon: Icons.check_circle,
            color: Colors.orange,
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
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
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
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _updateProfile,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(),
            _buildStatsSection(),
            if (!_isEditing) _buildSettingsSection(),
            _buildProfileForm(),
            if (!_isEditing) _buildDangerZone(context), // Pass context here
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}