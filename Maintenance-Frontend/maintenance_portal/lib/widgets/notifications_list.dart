import 'package:flutter/material.dart';

import '../models/notification.dart' as notification_model;
import '../services/api_service.dart';
import 'loading_indicator.dart';

class NotificationsList extends StatefulWidget {
  final String plantId;

  const NotificationsList({Key? key, required this.plantId}) : super(key: key);

  @override
  State<NotificationsList> createState() => _NotificationsListState();
}

class _NotificationsListState extends State<NotificationsList> {
  final ApiService _apiService = ApiService();
  late Future<notification_model.NotificationResponse> _notificationsFuture;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    _notificationsFuture = _apiService.getNotifications(widget.plantId);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _loadNotifications();
        });
      },
      child: FutureBuilder<notification_model.NotificationResponse>(
        future: _notificationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading notifications',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _loadNotifications();
                        });
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.notifications.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_off,
                      color: Colors.grey,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No notifications found',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'There are no notifications for this plant',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final notifications = snapshot.data!.notifications;
          
          // Group notifications by priority
          final Map<String, List<notification_model.Notification>> groupedNotifications = {};
          
          for (var notification in notifications) {
            final priority = notification.priorityLevel;
            if (!groupedNotifications.containsKey(priority)) {
              groupedNotifications[priority] = [];
            }
            groupedNotifications[priority]!.add(notification);
          }
          
          // Sort priority keys (High, Medium, Low, Normal)
          final priorityOrder = ['High', 'Medium', 'Low', 'Normal'];
          final sortedKeys = groupedNotifications.keys.toList()
            ..sort((a, b) => priorityOrder.indexOf(a) - priorityOrder.indexOf(b));

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: sortedKeys.length,
            itemBuilder: (context, index) {
              final priority = sortedKeys[index];
              final priorityNotifications = groupedNotifications[priority]!;
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Priority Header
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Color(priorityNotifications.first.priorityColor),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$priority Priority (${priorityNotifications.length})',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Notifications in this priority group
                  ...priorityNotifications.map((notification) => Card(
                    margin: const EdgeInsets.only(bottom: 8.0),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      title: Text(
                        '${notification.qmart} - ${notification.qmtxt}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Notification #: ${notification.qmnum}'),
                          Text('Equipment: ${notification.equnr}'),
                          Text('Functional Location: ${notification.iloan}'),
                          Text('Created: ${notification.qmdab}'),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          '/notification_detail',
                          arguments: notification,
                        );
                      },
                    ),
                  )),
                  
                  // Divider between priority groups
                  if (index < sortedKeys.length - 1)
                    const Divider(height: 32),
                ],
              );
            },
          );
        },
      ),
    );
  }
}