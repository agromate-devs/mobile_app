import 'package:agromate_mobile_app/models/Plant.dart';
import 'package:agromate_mobile_app/widgets/PlantCard.dart';
import 'package:flutter/material.dart';

class AgrosmartMetricsCard extends StatelessWidget {
  final Map<String, dynamic>? metrics;
  final Plant plant;
  final String id;

  const AgrosmartMetricsCard({
    super.key,
    required this.metrics,
    required this.plant,
    required this.id,
  });

  @override
  Widget build(BuildContext context) {
    if (metrics == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              plant.name,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A5F),
              ),
            ),
            const SizedBox(height: PlantSearchCard.heightSpacing),
            const Text(
              'No data available',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    // Extract relevant metrics from the data
    final temperature = metrics?['temperature'];
    final humidity = metrics?['humidity'];
    final soil = metrics?['soil'];
    final light = metrics?['light'];
    final timestamp = metrics?['time'].toString() ?? '';

    final imageSize = 80.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: imageSize,
            height: imageSize,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(16),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                '${PlantSearchCard.apiUrl}/plants/${plant.image}',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    // Fallback icon if image is not available or fails to load.
                    child: Icon(
                      Icons.local_florist,
                      size: imageSize,
                      color: Colors.grey[400],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${plant.name} - ${id.substring(8, 12)}",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                Row(
                  children: [
                    MetricBox(
                      title: 'Temperature',
                      value: (temperature as double).toStringAsFixed(2),
                      unit: '°C',
                    ),
                    const SizedBox(width: 24),
                    MetricBox(
                      title: 'Humidity',
                      value: (humidity as double).toStringAsFixed(2),
                      unit: '%',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "Last updated: ${_formatTimestamp(timestamp)}",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black45,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(String timestamp) {
    try {
      debugPrint("Original timestamp: ${timestamp.split('.').first}");

      final dateTime = DateTime.fromMillisecondsSinceEpoch(
        int.parse(timestamp.split('.').first),
      );
      debugPrint("Parsed timestamp: $dateTime");
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      debugPrint("Error parsing timestamp: $e");
      return timestamp;
    }
  }
}

class MetricBox extends StatelessWidget {
  final String title;
  final String value;
  final String unit;

  const MetricBox({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: PlantSearchCard.heightSpacing),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: PlantSearchCard.heightSpacing),
        Text(
          '$value $unit',
          style: TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
