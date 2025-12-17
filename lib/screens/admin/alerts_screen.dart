import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  _AlertsScreenState createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final AdminProvider _adminProvider = AdminProvider();

  String _selectedType = 'all';
  String _selectedStatus = 'all';
  String _selectedSeverity = 'all';
  DateTime? _selectedFromDate;
  DateTime? _selectedToDate;

  bool _isLoading = false;
  bool _showFilters = false;
  bool _showCreateForm = false;

  final List<String> _typeOptions = [
    'all',
    'delay',
    'cancellation',
    'boarding',
    'arrival',
    'promotion'
  ];

  final Map<String, String> _typeLabels = {
    'all': 'Tous',
    'delay': 'Retard',
    'cancellation': 'Annulation',
    'boarding': 'Embarquement',
    'arrival': 'Arrivée',
    'promotion': 'Promotion',
  };

  final List<String> _statusOptions = ['all', 'scheduled', 'sent', 'failed'];
  final Map<String, String> _statusLabels = {
    'all': 'Tous',
    'scheduled': 'Planifié',
    'sent': 'Envoyé',
    'failed': 'Échoué',
  };

  final List<String> _severityOptions = ['all', 'info', 'warning', 'critical'];
  final Map<String, String> _severityLabels = {
    'all': 'Tous',
    'info': 'Information',
    'warning': 'Avertissement',
    'critical': 'Critique',
  };

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    setState(() => _isLoading = true);

    String dateFrom = '';
    String dateTo = '';

    if (_selectedFromDate != null) {
      dateFrom = DateFormat('yyyy-MM-dd').format(_selectedFromDate!);
    }
    if (_selectedToDate != null) {
      dateTo = DateFormat('yyyy-MM-dd').format(_selectedToDate!);
    }

    await _adminProvider.loadAlerts(
      status: _selectedStatus,
      type: _selectedType,
      dateFrom: dateFrom,
      dateTo: dateTo,
    );

    setState(() => _isLoading = false);
  }

  Future<void> _selectDate(BuildContext context, bool isFromDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isFromDate
          ? (_selectedFromDate ?? DateTime.now())
          : (_selectedToDate ?? DateTime.now().add(const Duration(days: 7))),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isFromDate) {
          _selectedFromDate = picked;
        } else {
          _selectedToDate = picked;
        }
      });
      _loadAlerts();
    }
  }

  void _showAlertDetails(Map<String, dynamic> alert) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AlertDetailsSheet(alert: alert),
    );
  }

  void _showCreateAlertDialog() {
    setState(() => _showCreateForm = true);
  }

  void _resendAlert(int alertId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renvoyer l\'alerte'),
        content: const Text('Voulez-vous renvoyer cette alerte ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // TODO: Implémenter le renvoi d'alerte
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Alerte renvoyée')),
              );
              await _loadAlerts();
            },
            child: const Text('Renvoyer'),
          ),
        ],
      ),
    );
  }

  void _deleteAlert(int alertId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer l\'alerte'),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette alerte ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // TODO: Implémenter la suppression d'alerte
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Alerte supprimée')),
              );
              await _loadAlerts();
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

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'info':
        return Colors.blue;
      case 'warning':
        return Colors.orange;
      case 'critical':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'sent':
        return Colors.green;
      case 'scheduled':
        return Colors.blue;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'delay':
        return Icons.schedule;
      case 'cancellation':
        return Icons.cancel;
      case 'boarding':
        return Icons.directions_bus;
      case 'arrival':
        return Icons.location_on;
      case 'promotion':
        return Icons.local_offer;
      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    final alerts = _adminProvider.alerts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Alertes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateAlertDialog,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              setState(() => _showFilters = !_showFilters);
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAlerts,
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Filtres
              if (_showFilters)
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey[50],
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedType,
                              decoration: const InputDecoration(
                                labelText: 'Type',
                                border: OutlineInputBorder(),
                              ),
                              items: _typeOptions.map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(_typeLabels[type]!),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() => _selectedType = value!);
                                _loadAlerts();
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedStatus,
                              decoration: const InputDecoration(
                                labelText: 'Statut',
                                border: OutlineInputBorder(),
                              ),
                              items: _statusOptions.map((status) {
                                return DropdownMenuItem(
                                  value: status,
                                  child: Text(_statusLabels[status]!),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() => _selectedStatus = value!);
                                _loadAlerts();
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedSeverity,
                              decoration: const InputDecoration(
                                labelText: 'Sévérité',
                                border: OutlineInputBorder(),
                              ),
                              items: _severityOptions.map((severity) {
                                return DropdownMenuItem(
                                  value: severity,
                                  child: Text(_severityLabels[severity]!),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() => _selectedSeverity = value!);
                                _loadAlerts();
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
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
                                          : 'Date début',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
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
                                          : 'Date fin',
                                    ),
                                  ],
                                ),
                              ),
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
                      value: alerts.length.toString(),
                      label: 'Total',
                      icon: Icons.notifications,
                      color: Colors.blue,
                    ),
                    _buildStatItem(
                      value: alerts.where((a) => a['status'] == 'sent').length.toString(),
                      label: 'Envoyées',
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),
                    _buildStatItem(
                      value: alerts.where((a) => a['status'] == 'scheduled').length.toString(),
                      label: 'Planifiées',
                      icon: Icons.schedule,
                      color: Colors.orange,
                    ),
                    _buildStatItem(
                      value: alerts.where((a) => a['severity'] == 'critical').length.toString(),
                      label: 'Critiques',
                      icon: Icons.warning,
                      color: Colors.red,
                    ),
                  ],
                ),
              ),

              // Liste des alertes
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : alerts.isEmpty
                    ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_none, size: 60, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Aucune alerte trouvée',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: alerts.length,
                  itemBuilder: (context, index) {
                    final alert = alerts[index];
                    return AlertCard(
                      alert: alert,
                      onTap: () => _showAlertDetails(alert),
                      onResend: () => _resendAlert(alert['id']),
                      onDelete: () => _deleteAlert(alert['id']),
                      severityColor: _getSeverityColor(alert['severity']),
                      statusColor: _getStatusColor(alert['status']),
                      typeIcon: _getTypeIcon(alert['alert_type']),
                    );
                  },
                ),
              ),
            ],
          ),

          // Formulaire de création d'alerte
          if (_showCreateForm)
            CreateAlertForm(
              onClose: () => setState(() => _showCreateForm = false),
              onCreated: () {
                setState(() => _showCreateForm = false);
                _loadAlerts();
              },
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
}

class AlertCard extends StatelessWidget {
  final Map<String, dynamic> alert;
  final VoidCallback onTap;
  final VoidCallback onResend;
  final VoidCallback onDelete;
  final Color severityColor;
  final Color statusColor;
  final IconData typeIcon;

  const AlertCard({
    super.key,
    required this.alert,
    required this.onTap,
    required this.onResend,
    required this.onDelete,
    required this.severityColor,
    required this.statusColor,
    required this.typeIcon,
  });

  @override
  Widget build(BuildContext context) {
    final scheduledTime = alert['scheduled_time'] != null
        ? DateTime.parse(alert['scheduled_time'])
        : null;
    final sentTime = alert['sent_time'] != null
        ? DateTime.parse(alert['sent_time'])
        : null;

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
              // En-tête
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: severityColor.withOpacity(0.1),
                    child: Icon(typeIcon, color: severityColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert['title'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getTypeLabel(alert['alert_type']),
                          style: TextStyle(
                            fontSize: 12,
                            color: severityColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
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
                      _getStatusLabel(alert['status']),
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

              // Message
              Text(
                alert['message'],
                style: const TextStyle(fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              // Informations
              Row(
                children: [
                  if (scheduledTime != null) ...[
                    _buildInfoItem(
                      icon: Icons.schedule,
                      text: DateFormat('dd/MM HH:mm').format(scheduledTime),
                    ),
                    const SizedBox(width: 16),
                  ],
                  if (sentTime != null) ...[
                    _buildInfoItem(
                      icon: Icons.send,
                      text: DateFormat('dd/MM HH:mm').format(sentTime),
                    ),
                    const SizedBox(width: 16),
                  ],
                  if (alert['departure_station'] != null && alert['arrival_station'] != null)
                    _buildInfoItem(
                      icon: Icons.route,
                      text: '${alert['departure_station']} → ${alert['arrival_station']}',
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // Actions
              Row(
                children: [
                  if (alert['status'] == 'failed')
                    OutlinedButton.icon(
                      onPressed: onResend,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Renvoyer'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange,
                        side: const BorderSide(color: Colors.orange),
                      ),
                    ),
                  const Spacer(),
                  if (alert['status'] != 'sent')
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        // TODO: Éditer l'alerte
                      },
                    ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'delay': return 'Retard';
      case 'cancellation': return 'Annulation';
      case 'boarding': return 'Embarquement';
      case 'arrival': return 'Arrivée';
      case 'promotion': return 'Promotion';
      default: return type;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'scheduled': return 'Planifié';
      case 'sent': return 'Envoyé';
      case 'failed': return 'Échoué';
      default: return status;
    }
  }
}

class AlertDetailsSheet extends StatelessWidget {
  final Map<String, dynamic> alert;

  const AlertDetailsSheet({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    final scheduledTime = alert['scheduled_time'] != null
        ? DateTime.parse(alert['scheduled_time'])
        : null;
    final sentTime = alert['sent_time'] != null
        ? DateTime.parse(alert['sent_time'])
        : null;
    final createdTime = DateTime.parse(alert['created_at']);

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
                'Détails de l\'alerte',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Titre et type
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert['title'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Chip(
                            label: Text(
                              _getTypeLabel(alert['alert_type']),
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: _getTypeColor(alert['alert_type']),
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(
                              _getSeverityLabel(alert['severity']),
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: _getSeverityColor(alert['severity']),
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(
                              _getStatusLabel(alert['status']),
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: _getStatusColor(alert['status']),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Message
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Message',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        alert['message'],
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Informations temporelles
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dates et heures',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildDateTimeItem(
                        label: 'Créée le:',
                        dateTime: createdTime,
                      ),
                      if (scheduledTime != null)
                        _buildDateTimeItem(
                          label: 'Planifiée pour:',
                          dateTime: scheduledTime,
                        ),
                      if (sentTime != null)
                        _buildDateTimeItem(
                          label: 'Envoyée le:',
                          dateTime: sentTime,
                        ),
                    ],
                  ),
                ),
              ),

              if (alert['departure_station'] != null) ...[
                const SizedBox(height: 16),

                // Informations trajet
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Trajet concerné',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${alert['departure_station']} → ${alert['arrival_station']}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        if (alert['departure_time'] != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            DateFormat('EEEE d MMMM yyyy HH:mm', 'fr_FR')
                                .format(DateTime.parse(alert['departure_time'])),
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // Destinataires
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Destinataires',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        alert['recipients'] == 'all'
                            ? 'Tous les clients du trajet'
                            : 'Clients spécifiques',
                        style: const TextStyle(fontSize: 14),
                      ),
                      // TODO: Afficher la liste des destinataires
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Statistiques
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Clients touchés',
                      value: '0', // TODO: Récupérer le nombre réel
                      icon: Icons.people,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      title: 'Taux d\'ouverture',
                      value: '0%', // TODO: Récupérer le taux réel
                      icon: Icons.visibility,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Boutons d'action
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Éditer l'alerte
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Modifier'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Renvoyer l'alerte
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Renvoyer'),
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
                  // TODO: Voir les statistiques détaillées
                },
                icon: const Icon(Icons.analytics),
                label: const Text('Voir les statistiques'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimeItem({
    required String label,
    required DateTime dateTime,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(width: 16),
          Text(
            DateFormat('dd/MM/yyyy HH:mm').format(dateTime),
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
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

  Color _getTypeColor(String type) {
    switch (type) {
      case 'delay': return Colors.orange;
      case 'cancellation': return Colors.red;
      case 'boarding': return Colors.blue;
      case 'arrival': return Colors.green;
      case 'promotion': return Colors.purple;
      default: return Colors.grey;
    }
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'info': return Colors.blue;
      case 'warning': return Colors.orange;
      case 'critical': return Colors.red;
      default: return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'scheduled': return Colors.blue;
      case 'sent': return Colors.green;
      case 'failed': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'delay': return 'Retard';
      case 'cancellation': return 'Annulation';
      case 'boarding': return 'Embarquement';
      case 'arrival': return 'Arrivée';
      case 'promotion': return 'Promotion';
      default: return type;
    }
  }

  String _getSeverityLabel(String severity) {
    switch (severity) {
      case 'info': return 'Information';
      case 'warning': return 'Avertissement';
      case 'critical': return 'Critique';
      default: return severity;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'scheduled': return 'Planifié';
      case 'sent': return 'Envoyé';
      case 'failed': return 'Échoué';
      default: return status;
    }
  }
}

class CreateAlertForm extends StatefulWidget {
  final VoidCallback onClose;
  final VoidCallback onCreated;

  const CreateAlertForm({
    super.key,
    required this.onClose,
    required this.onCreated,
  });

  @override
  _CreateAlertFormState createState() => _CreateAlertFormState();
}

class _CreateAlertFormState extends State<CreateAlertForm> {
  final _formKey = GlobalKey<FormState>();
  final AdminProvider _adminProvider = AdminProvider();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  String _selectedType = 'delay';
  String _selectedSeverity = 'info';
  String _selectedStatus = 'scheduled';
  int? _selectedTripId;
  DateTime? _selectedScheduledTime;
  String _recipients = 'all';

  bool _isLoading = false;
  List<dynamic> _trips = [];

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    try {
      // TODO: Charger les trajets à venir
    } catch (e) {
      // Gérer l'erreur
    }
  }

  Future<void> _selectScheduledTime() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _selectedScheduledTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _createAlert() async {
    if (!_formKey.currentState!.validate()) return;

    final alertData = {
      'alert_type': _selectedType,
      'title': _titleController.text,
      'message': _messageController.text,
      'severity': _selectedSeverity,
      'status': _selectedStatus,
      'recipients': _recipients,
      if (_selectedTripId != null) 'trip_id': _selectedTripId,
      if (_selectedScheduledTime != null)
        'scheduled_time': _selectedScheduledTime!.toIso8601String(),
    };

    setState(() => _isLoading = true);

    try {
      final result = await _adminProvider.createAlert(alertData);

      if (result['success']) {
        widget.onCreated();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alerte créée avec succès')),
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

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Container(
            width: 600,
            height: 700,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Créer une nouvelle alerte',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: widget.onClose,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Type et sévérité
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _selectedType,
                                  decoration: const InputDecoration(
                                    labelText: 'Type d\'alerte *',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'delay',
                                      child: Text('Retard'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'cancellation',
                                      child: Text('Annulation'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'boarding',
                                      child: Text('Embarquement'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'arrival',
                                      child: Text('Arrivée'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'promotion',
                                      child: Text('Promotion'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    setState(() => _selectedType = value!);
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _selectedSeverity,
                                  decoration: const InputDecoration(
                                    labelText: 'Sévérité *',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'info',
                                      child: Text('Information'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'warning',
                                      child: Text('Avertissement'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'critical',
                                      child: Text('Critique'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    setState(() => _selectedSeverity = value!);
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Titre
                          TextFormField(
                            controller: _titleController,
                            decoration: const InputDecoration(
                              labelText: 'Titre *',
                              border: OutlineInputBorder(),
                            ),
                            maxLength: 200,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer un titre';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // Message
                          TextFormField(
                            controller: _messageController,
                            decoration: const InputDecoration(
                              labelText: 'Message *',
                              border: OutlineInputBorder(),
                              alignLabelWithHint: true,
                            ),
                            maxLines: 4,
                            maxLength: 1000,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer un message';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // Trajet (optionnel)
                          DropdownButtonFormField<int?>(
                            value: _selectedTripId,
                            decoration: const InputDecoration(
                              labelText: 'Trajet concerné (optionnel)',
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              const DropdownMenuItem<int?>(
                                value: null,
                                child: Text('Aucun trajet spécifique'),
                              ),
                              ..._trips.map<DropdownMenuItem<int?>>((trip) {
                                return DropdownMenuItem<int?>(
                                  value: trip['id'] as int?,
                                  child: Text(
                                    '${trip['departure_station']} → ${trip['arrival_station']} - ${DateFormat('dd/MM HH:mm').format(DateTime.parse(trip['departure_time']))}',
                                  ),
                                );
                              }).toList(),
                            ],
                            onChanged: (value) {
                              setState(() => _selectedTripId = value);
                            },
                          ),
                          const SizedBox(height: 16),

                          // Destinataires
                          DropdownButtonFormField<String>(
                            value: _recipients,
                            decoration: const InputDecoration(
                              labelText: 'Destinataires *',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'all',
                                child: Text('Tous les clients du trajet'),
                              ),
                              DropdownMenuItem(
                                value: 'specific',
                                child: Text('Clients spécifiques'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() => _recipients = value!);
                            },
                          ),

                          const SizedBox(height: 16),

                          // Date de planification
                          InkWell(
                            onTap: _selectScheduledTime,
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.schedule, color: Colors.blue),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Planifier pour plus tard',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _selectedScheduledTime != null
                                              ? DateFormat('dd/MM/yyyy HH:mm').format(_selectedScheduledTime!)
                                              : 'Envoyer immédiatement',
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_drop_down),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Statut
                          DropdownButtonFormField<String>(
                            value: _selectedStatus,
                            decoration: const InputDecoration(
                              labelText: 'Statut *',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'scheduled',
                                child: Text('Planifié'),
                              ),
                              DropdownMenuItem(
                                value: 'sent',
                                child: Text('Envoyer maintenant'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() => _selectedStatus = value!);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Boutons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: widget.onClose,
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _createAlert,
                          child: _isLoading
                              ? const CircularProgressIndicator()
                              : const Text('Créer l\'alerte'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}