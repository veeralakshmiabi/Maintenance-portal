import 'package:flutter/material.dart';

import '../models/work_order.dart';

class WorkOrderDetailPage extends StatelessWidget {
  const WorkOrderDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final workOrder = ModalRoute.of(context)!.settings.arguments as WorkOrder;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Order Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with work order number and status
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
                          'Order ${workOrder.orderNumber}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        _buildStatusChip(workOrder.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      workOrder.description,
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
                _buildInfoRow('Equipment ID', workOrder.equipmentId),
                _buildInfoRow('Equipment Description', workOrder.equipmentDescription),
                _buildInfoRow('Functional Location', workOrder.functionalLocation),
              ],
            ),
            
            // Work order details
            _buildSectionCard(
              context,
              'Work Order Details',
              Icons.info_outline,
              [
                _buildInfoRow('Created On', workOrder.createdOn),
                _buildInfoRow('Created By', workOrder.createdBy),
                _buildInfoRow('Due Date', workOrder.dueDate),
                _buildInfoRow('Priority', workOrder.priority),
                _buildInfoRow('Type', workOrder.orderType),
              ],
            ),
            
            // Operations
            _buildSectionCard(
              context,
              'Operations',
              Icons.build_outlined,
              [
                for (int i = 0; i < workOrder.operations.length; i++)
                  _buildOperationItem(context, i + 1, workOrder.operations[i]),
              ],
            ),
            
            // Long text
            if (workOrder.longText.isNotEmpty)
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
                      Text(workOrder.longText),
                    ],
                  ),
                ),
              ),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (workOrder.status == 'Open')
                  ElevatedButton.icon(
                    onPressed: () {
                      // In a real app, this would update the work order status
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Work order status updated to In Progress'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Work'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                if (workOrder.status == 'In Progress')
                  ElevatedButton.icon(
                    onPressed: () {
                      // In a real app, this would update the work order status
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Work order completed successfully'),
                          backgroundColor: Colors.green,
                        ),
                      );
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Complete'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: () {
                    // In a real app, this would download the work order details
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Work order details downloaded'),
                        backgroundColor: Colors.blue,
                      ),
                    );
                  },
                  icon: const Icon(Icons.download),
                  label: const Text('Download'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color statusColor;
    switch (status) {
      case 'Open':
        statusColor = Colors.blue;
        break;
      case 'In Progress':
        statusColor = Colors.orange;
        break;
      case 'Completed':
        statusColor = Colors.green;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              color: statusColor,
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

  Widget _buildOperationItem(BuildContext context, int index, Map<String, String> operation) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$index',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  operation['description'] ?? 'No description',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getOperationStatusColor(operation['status'] ?? 'Pending').withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  operation['status'] ?? 'Pending',
                  style: TextStyle(
                    color: _getOperationStatusColor(operation['status'] ?? 'Pending'),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildInfoRow('Work Center', operation['workCenter'] ?? 'N/A'),
          _buildInfoRow('Duration', operation['duration'] ?? 'N/A'),
          if (operation['notes'] != null && operation['notes']!.isNotEmpty)
            _buildInfoRow('Notes', operation['notes']!),
        ],
      ),
    );
  }

  Color _getOperationStatusColor(String status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'In Progress':
        return Colors.orange;
      case 'Pending':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}