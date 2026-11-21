import 'package:flutter/material.dart';

import '../../../models/Plant.dart';

class _PlantCharacteristicCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _PlantCharacteristicCard({
    super.key,
    required this.icon,
    this.iconColor = Colors.green,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PlantCharacteristicsSection extends StatelessWidget {
  final Plant plant;

  const PlantCharacteristicsSection({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Characteristics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        _PlantCharacteristicCard(
          icon: Icons.thermostat,
          iconColor: Colors.orange,
          label: 'Temperature',
          value:
              '${plant.temperatureMin.toInt()}°C - ${plant.temperatureMax.toInt()}°C',
        ),
        const SizedBox(height: 12),
        _PlantCharacteristicCard(
          icon: Icons.opacity,
          iconColor: Colors.blue,
          label: 'Humidity',
          value: '${plant.humidity}%',
        ),
        const SizedBox(height: 12),
        _PlantCharacteristicCard(
          icon: Icons.light_mode,
          iconColor: plant.getLightColor().value,
          label: 'Light color',
          value: plant.getLightColor().name,
        ),
      ],
    );
  }
}
