import 'package:flutter/material.dart';

import '../models/notification.dart' as notification_model;

class NotificationDetailPage extends StatelessWidget {
  const NotificationDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final notification = ModalRoute.of(context)!.settings.arguments as notification_model.Notification;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with notification number and priority
            Card(
              margin: const EdgeInsets.only(bottom: 16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Notification ${notification.qmnum}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        _buildPriorityChip(notification.priorityLevel, notification.priorityColor),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      notification.qmtxt,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
            
            // Equipment information
            _buildSectionCard(
              context,
              'Equipment Information',
              Icons.precision_manufacturing,
              [
                _buildInfoRow('Equipment ID', notification.equnr),
                _buildInfoRow('Equipment Description', notification.eqktx),
                _buildInfoRow('Functional Location', notification.funcloc),
              ],
            ),
            
            // Notification details
            _buildSectionCard(
              context,
              'Notification Details',
              Icons.info_outline,
              [
                _buildInfoRow('Created On', notification.createdOn),
                _buildInfoRow('Created By', notification.createdBy),
                _buildInfoRow('Status', notification.status),
                _buildInfoRow('Type', notification.notificationType),
              ],
            ),
            
            // Damage details
            _buildSectionCard(
              context,
              'Damage Information',
              Icons.warning_amber,
              [
                _buildInfoRow('Damage Code', notification.damageCode),
                _buildInfoRow('Damage Description', notification.damageDescription),
                _buildInfoRow('Cause Code', notification.causeCode),
                _buildInfoRow('Cause Description', notification.causeDescription),
              ],
            ),
            
            // Long text
            if (notification.longText.isNotEmpty)
              Card(
                margin: const EdgeInsets.only(bottom: 16.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.description_outlined),
                          const SizedBox(width: 8),
                          Text(
                            'Description',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 8),
                      Text(notification.longText),
                    ],
                  ),
                ),
              ),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    // In a real app, this would create a work order from the notification
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Work order created successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: const Icon(Icons.assignment),
                  label: const Text('Create Work Order'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    // In a real app, this would mark the notification as completed
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Notification completed'),
                        backgroundColor: Colors.blue,
                      ),
                    );
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Complete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityChip(String priority, int colorValue) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Color(colorValue).withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(colorValue)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: Color(colorValue),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$priority Priority',
            style: TextStyle(
              color: Color(colorValue),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context, String title, IconData icon, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}