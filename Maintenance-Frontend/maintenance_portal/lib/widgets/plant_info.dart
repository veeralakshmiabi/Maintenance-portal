import 'package:flutter/material.dart';
import '../models/plant.dart';

class PlantInfo extends StatelessWidget {
  final Plant plant;

  const PlantInfo({Key? key, required this.plant}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoSection(
                context,
                title: 'Plant Information',
                icon: Icons.factory,
                children: [
                  _buildInfoRow(context, 'Plant ID', plant.werks),
                  if (plant.name1 != null) _buildInfoRow(context, 'Plant Name', plant.name1!),
                  if (plant.ort01 != null) _buildInfoRow(context, 'Location', plant.ort01!),
                ],
              ),
              const SizedBox(height: 24),
              _buildInfoSection(
                context,
                title: 'Maintenance Contact',
                icon: Icons.engineering,
                children: [
                  _buildInfoRow(context, 'Main Engineer', plant.mainEngineer),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const Divider(),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}