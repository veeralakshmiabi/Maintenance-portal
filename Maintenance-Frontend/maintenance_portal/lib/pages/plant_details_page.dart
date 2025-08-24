import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/plant.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/notifications_list.dart';
import '../widgets/work_orders_list.dart';
import '../widgets/plant_info.dart';

class PlantDetailsPage extends StatefulWidget {
  const PlantDetailsPage({Key? key}) : super(key: key);

  @override
  State<PlantDetailsPage> createState() => _PlantDetailsPageState();
}

class _PlantDetailsPageState extends State<PlantDetailsPage> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  late TabController _tabController;
  late Future<PlantDetailsResponse> _plantDetailsFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadPlantDetails();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadPlantDetails() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final selectedPlant = userProvider.selectedPlant;
    
    if (selectedPlant != null) {
      _plantDetailsFuture = _apiService.getPlantDetails(selectedPlant);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final selectedPlant = userProvider.selectedPlant;

    if (selectedPlant == null) {
      // Redirect to dashboard if no plant is selected
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/dashboard');
      });
      return const Scaffold(body: LoadingIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Plant $selectedPlant'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Plant Info', icon: Icon(Icons.info)),
            Tab(text: 'Notifications', icon: Icon(Icons.notifications)),
            Tab(text: 'Work Orders', icon: Icon(Icons.work)),
          ],
        ),
      ),
      body: FutureBuilder<PlantDetailsResponse>(
        future: _plantDetailsFuture,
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
                      'Error loading plant details',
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
                          _loadPlantDetails();
                        });
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.plants.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.factory_outlined,
                      color: Colors.grey,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No plant details found',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            );
          }

          final plant = snapshot.data!.plants.first;
          
          return Column(
            children: [
              // Plant Info Header
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Theme.of(context).colorScheme.surfaceVariant,
                child: Row(
                  children: [
                    Icon(
                      Icons.factory,
                      size: 40,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plant.name1 ?? 'Plant ${plant.werks}',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          if (plant.ort01 != null) ...[  
                            const SizedBox(height: 4),
                            Text(
                              'Location: ${plant.ort01}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Plant Info Tab
                    PlantInfo(plant: plant),
                    
                    // Notifications Tab
                    NotificationsList(plantId: selectedPlant),
                    
                    // Work Orders Tab
                    WorkOrdersList(plantId: selectedPlant, employeeId: '00001'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}