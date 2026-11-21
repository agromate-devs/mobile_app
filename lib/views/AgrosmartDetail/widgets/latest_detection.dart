import 'package:agromate/utils.dart';
import 'package:flutter/material.dart';

/// Formats the last irrigation epoch (seconds) sent by the agrosmart.
/// Returns "—" if the plant was never irrigated or value is missing
String formatLastIrrigation(num? epochSeconds) {
  if (epochSeconds == null || epochSeconds <= 0) return "—";
  final date = DateTime.fromMillisecondsSinceEpoch(
    epochSeconds.toInt() * 1000,
  ).toLocal();
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  final h = date.hour.toString().padLeft(2, '0');
  final min = date.minute.toString().padLeft(2, '0');
  return '$d/$m/${date.year} $h:$min';
}

class MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F7FA),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF1E3A5F), size: 20),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LatestDetection extends StatelessWidget {
  final Map<String, dynamic>? detection;

  const LatestDetection({super.key, required this.detection});

  @override
  Widget build(BuildContext context) {
    final data = detection;
    if (data == null) return const SizedBox.shrink();

    final temperature = (data['temperature'] as num?)?.toDouble();
    final humidity = (data['humidity'] as num?)?.toDouble();
    final soilMoisture = (data['soil_moisture'] as num?)?.toDouble();
    final lastIrrigation = data['last_irrigation'] as num?;
    final waterReserve = data['water_reserve'] as bool?;
    final timestamp = data['_time']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x11000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Latest detection',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF1E3A5F),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                MetricTile(
                  label: 'Temperature',
                  value: '${temperature?.toStringAsFixed(1) ?? "—"} °C',
                  icon: Icons.device_thermostat,
                ),
                const SizedBox(width: 12),
                MetricTile(
                  label: 'Humidity',
                  value: '${humidity?.toStringAsFixed(1) ?? "—"} %',
                  icon: Icons.water_drop,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                MetricTile(
                  label: 'Soil Moisture',
                  value: '${soilMoisture?.toStringAsFixed(1) ?? "—"} %',
                  icon: Icons.grass,
                ),
                const SizedBox(width: 12),
                MetricTile(
                  label: 'Last irrigation',
                  value: formatLastIrrigation(lastIrrigation),
                  icon: Icons.water,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                MetricTile(
                  label: 'Water tank',
                  value: waterReserve == null
                      ? '—'
                      : (waterReserve
                            ? 'Reserve, refill the tank'
                            : 'Above the reserve'),
                  icon: Icons.propane_tank,
                  valueColor: waterReserve == true ? Colors.red : null,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Updated: ${formatTimestamp(timestamp).split(" ").first}',
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
