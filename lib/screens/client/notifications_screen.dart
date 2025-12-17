import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/client_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ClientProvider _clientProvider = ClientProvider();
  bool _isLoading = false;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    await _clientProvider.loadNotifications();
    setState(() => _isLoading = false);
  }

  Future<void> _markAsRead(int notificationId) async {
    await _clientProvider.markNotificationAsRead(notificationId);
  }

  Future<void> _markAllAsRead() async {
    await _clientProvider.markAllNotificationsAsRead();
  }

  void _clearAllNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Effacer toutes les notifications'),
        content: const Text(
          'Voulez-vous effacer toutes les notifications ? Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implémenter la suppression de toutes les notifications
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications effacées')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Effacer'),
          ),
        ],
      ),
    );
  }

  List<dynamic> _getFilteredNotifications() {
    final notifications = _clientProvider.notifications;

    if (_selectedFilter == 'all') {
      return notifications;
    } else if (_selectedFilter == 'unread') {
      return notifications.where((n) => n['is_read'] == 0).toList();
    } else {
      return notifications.where((n) => n['notification_type'] == _selectedFilter).toList();
    }
  }

  IconData _getNotificationIcon(String type) {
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
      case 'payment':
        return Icons.payments;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'delay':
        return Colors.orange;
      case 'cancellation':
        return Colors.red;
      case 'boarding':
        return Colors.blue;
      case 'arrival':
        return Colors.green;
      case 'promotion':
        return Colors.purple;
      case 'payment':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _getNotificationTypeLabel(String type) {
    switch (type) {
      case 'delay':
        return 'Retard';
      case 'cancellation':
        return 'Annulation';
      case 'boarding':
        return 'Embarquement';
      case 'arrival':
        return 'Arrivée';
      case 'promotion':
        return 'Promotion';
      case 'payment':
        return 'Paiement';
      default:
        return 'Notification';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredNotifications = _getFilteredNotifications();
    final unreadCount = _clientProvider.unreadNotificationsCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unreadCount > 0)
            IconButton(
              icon: Badge(
                label: Text(unreadCount.toString()),
                child: const Icon(Icons.mark_email_read),
              ),
              onPressed: _markAllAsRead,
              tooltip: 'Marquer tout comme lu',
            ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _clearAllNotifications,
            tooltip: 'Effacer toutes les notifications',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotifications,
          ),
        ],
      ),
      body: Column(
        children: [
          // En-tête avec statistiques
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[50]!, Colors.blue[100]!],
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Vos notifications',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Badge(
                      label: Text(unreadCount.toString()),
                      backgroundColor: Colors.red,
                      textColor: Colors.white,
                      child: const Text(
                        'Non lues',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Filtres
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'Toutes'),
                      const SizedBox(width: 8),
                      _buildFilterChip('unread', 'Non lues'),
                      const SizedBox(width: 8),
                      _buildFilterChip('delay', 'Retards'),
                      const SizedBox(width: 8),
                      _buildFilterChip('boarding', 'Embarquement'),
                      const SizedBox(width: 8),
                      _buildFilterChip('promotion', 'Promotions'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Liste des notifications
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredNotifications.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
              onRefresh: _loadNotifications,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredNotifications.length,
                itemBuilder: (context, index) {
                  final notification = filteredNotifications[index];
                  return NotificationCard(
                    notification: notification,
                    onTap: () => _markAsRead(notification['id']),
                    icon: _getNotificationIcon(
                        notification['notification_type'] ?? 'general'),
                    color: _getNotificationColor(
                        notification['notification_type'] ?? 'general'),
                    typeLabel: _getNotificationTypeLabel(
                        notification['notification_type'] ?? 'general'),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 20),
          const Text(
            'Aucune notification',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _selectedFilter == 'all'
                ? 'Vous n\'avez pas encore de notification'
                : 'Aucune notification ${_selectedFilter == 'unread' ? 'non lue' : 'de ce type'}',
            style: const TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadNotifications,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualiser'),
          ),
        ],
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final Map<String, dynamic> notification;
  final VoidCallback onTap;
  final IconData icon;
  final Color color;
  final String typeLabel;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
    required this.icon,
    required this.color,
    required this.typeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final isRead = notification['is_read'] == 1;
    final createdAt = DateTime.parse(notification['created_at']);
    final timeAgo = _getTimeAgo(createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isRead ? 1 : 2,
      color: isRead ? Colors.white : Colors.blue[50],
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),

              // Contenu
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: color),
                          ),
                          child: Text(
                            typeLabel,
                            style: TextStyle(
                              fontSize: 12,
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          timeAgo,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Titre
                    Text(
                      notification['title'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Message
                    Text(
                      notification['message'],
                      style: const TextStyle(fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Indicateur non lu
                    if (!isRead) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Non lue',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Bouton actions
              PopupMenuButton<String>(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'read',
                    child: Row(
                      children: [
                        Icon(Icons.check, size: 20),
                        SizedBox(width: 8),
                        Text('Marquer comme lu'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Supprimer'),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'read') {
                    onTap();
                  } else if (value == 'delete') {
                    // TODO: Supprimer la notification
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'À l\'instant';
    } else if (difference.inMinutes < 60) {
      return 'Il y a ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Il y a ${difference.inHours} h';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays} j';
    } else {
      return DateFormat('dd/MM/yyyy').format(date);
    }
  }
}

class NotificationDetailSheet extends StatelessWidget {
  final Map<String, dynamic> notification;

  const NotificationDetailSheet({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    final createdAt = DateTime.parse(notification['created_at']);
    final readAt = notification['read_at'] != null
        ? DateTime.parse(notification['read_at'])
        : null;
    final isRead = notification['is_read'] == 1;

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
                'Détails de la notification',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Type et statut
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Chip(
                    label: Text(
                      _getTypeLabel(notification['notification_type'] ?? 'general'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: _getColor(notification['notification_type'] ?? 'general'),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isRead ? Colors.green[50] : Colors.blue[50],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isRead ? Colors.green : Colors.blue,
                      ),
                    ),
                    child: Text(
                      isRead ? 'Lue' : 'Non lue',
                      style: TextStyle(
                        color: isRead ? Colors.green : Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Titre
              Text(
                notification['title'],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              // Message
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  notification['message'],
                  style: const TextStyle(fontSize: 16),
                ),
              ),

              const SizedBox(height: 24),

              // Informations
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informations',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        label: 'Reçue le:',
                        value: DateFormat('dd/MM/yyyy HH:mm').format(createdAt),
                      ),
                      if (readAt != null)
                        _buildInfoRow(
                          label: 'Lue le:',
                          value: DateFormat('dd/MM/yyyy HH:mm').format(readAt),
                        ),
                      if (notification['trip_id'] != null)
                        _buildInfoRow(
                          label: 'Trajet concerné:',
                          value: 'ID: ${notification['trip_id']}',
                          isClickable: true,
                          onTap: () {
                            // TODO: Naviguer vers le détail du trajet
                          },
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
                  if (!isRead)
                    ElevatedButton(
                      onPressed: () {
                        // TODO: Marquer comme lu
                        Navigator.pop(context);
                      },
                      child: const Text('Marquer comme lu'),
                    ),
                  if (isRead) const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () {
                      // TODO: Supprimer la notification
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text('Supprimer'),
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
    required String label,
    required String value,
    bool isClickable = false,
    VoidCallback? onTap,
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
          GestureDetector(
            onTap: isClickable ? onTap : null,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: isClickable ? Colors.blue : Colors.black,
                decoration: isClickable ? TextDecoration.underline : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'delay':
        return 'Retard';
      case 'cancellation':
        return 'Annulation';
      case 'boarding':
        return 'Embarquement';
      case 'arrival':
        return 'Arrivée';
      case 'promotion':
        return 'Promotion';
      case 'payment':
        return 'Paiement';
      default:
        return 'Notification';
    }
  }

  Color _getColor(String type) {
    switch (type) {
      case 'delay':
        return Colors.orange;
      case 'cancellation':
        return Colors.red;
      case 'boarding':
        return Colors.blue;
      case 'arrival':
        return Colors.green;
      case 'promotion':
        return Colors.purple;
      case 'payment':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}