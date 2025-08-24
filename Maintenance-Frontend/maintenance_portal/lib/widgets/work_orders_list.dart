import 'package:flutter/material.dart';

import '../models/work_order.dart';
import '../services/api_service.dart';
import 'loading_indicator.dart';

class WorkOrdersList extends StatefulWidget {
  final String plantId;
  final String employeeId;

  const WorkOrdersList({
    Key? key,
    required this.plantId,
    required this.employeeId,
  }) : super(key: key);

  @override
  State<WorkOrdersList> createState() => _WorkOrdersListState();
}

class _WorkOrdersListState extends State<WorkOrdersList> {
  final ApiService _apiService = ApiService();
  late Future<WorkOrderResponse> _workOrdersFuture;

  @override
  void initState() {
    super.initState();
    _loadWorkOrders();
  }

  void _loadWorkOrders() {
    _workOrdersFuture = _apiService.getWorkOrders(
      widget.plantId,
      widget.employeeId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _loadWorkOrders();
        });
      },
      child: FutureBuilder<WorkOrderResponse>(
        future: _workOrdersFuture,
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
                      'Error loading work orders',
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
                          _loadWorkOrders();
                        });
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.workOrders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.assignment_outlined,
                      color: Colors.grey,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No work orders found',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'There are no work orders assigned to you for this plant',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final workOrders = snapshot.data!.workOrders;
          
          // Group work orders by status
          final Map<String, List<WorkOrder>> groupedWorkOrders = {};
          
          for (var workOrder in workOrders) {
            final status = workOrder.status;
            if (!groupedWorkOrders.containsKey(status)) {
              groupedWorkOrders[status] = [];
            }
            groupedWorkOrders[status]!.add(workOrder);
          }
          
          // Sort status keys (Open, In Progress, Completed)
          final statusOrder = ['Open', 'In Progress', 'Completed'];
          final sortedKeys = groupedWorkOrders.keys.toList()
            ..sort((a, b) => statusOrder.indexOf(a) - statusOrder.indexOf(b));

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: sortedKeys.length,
            itemBuilder: (context, index) {
              final status = sortedKeys[index];
              final statusWorkOrders = groupedWorkOrders[status]!;
              
              // Define status color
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
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Header
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$status (${statusWorkOrders.length})',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Work orders in this status group
                  ...statusWorkOrders.map((workOrder) => Card(
                    margin: const EdgeInsets.only(bottom: 8.0),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      title: Text(
                        workOrder.description,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Order: ${workOrder.orderNumber}'),
                          Text('Equipment: ${workOrder.equipmentId}'),
                          Text('Due: ${workOrder.dueDate}'),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Navigate to work order detail
                        Navigator.of(context).pushNamed(
                          '/work_order_detail',
                          arguments: workOrder,
                        );
                      },
                    ),
                  )),
                  
                  // Divider between status groups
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