import 'package:agromate/models/owned_agrosmart.dart';
import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/widgets/plant_card.dart';
import 'package:agromate/widgets/plant_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../utils.dart';

class _AgrosmartMetricsCard extends StatelessWidget {
  final Map<String, dynamic>? metrics;
  final OwnedAgrosmart agrosmart;

  const _AgrosmartMetricsCard({required this.metrics, required this.agrosmart});

  final imageSize = 90.0;

  static const _titleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Color(0xFF1E3A5F),
  );

  String get _title =>
      "${agrosmart.plant.name} - ${agrosmart.alias ?? agrosmart.macAddress.substring(8, 12)}";

  @override
  Widget build(BuildContext context) {
    // Local copy so Dart can promote it to non-null after the check below
    final metrics = this.metrics;
    if (metrics == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlantImage(image: agrosmart.plant.image, size: imageSize),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_title, style: _titleStyle),
                  const SizedBox(height: PlantSearchCard.heightSpacing),
                  const Text(
                    'No data available',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Extract relevant metrics from the data
    final temperature = metrics['temperature'];
    final humidity = metrics['humidity'];
    final soilMoisture = metrics['soil_moisture'];
    final waterReserve = metrics['water_reserve'];
    final timestamp = metrics['_time'].toString();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PlantImage(image: agrosmart.plant.image, size: imageSize),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_title, style: _titleStyle),
                Row(
                  children: [
                    _MetricBox(
                      title: 'Temperature',
                      value: temperature.toStringAsFixed(2),
                      unit: '°C',
                    ),
                    const SizedBox(width: 24),
                    _MetricBox(
                      title: 'Humidity',
                      value: humidity.toStringAsFixed(2),
                      unit: '%',
                    ),
                  ],
                ),
                Row(
                  children: [
                    _MetricBox(
                      title: 'Soil Moisture',
                      value: soilMoisture.toStringAsFixed(2),
                      unit: '%',
                    ),
                    const SizedBox(width: 24),
                    _MetricBox(
                      title: 'Water tank',
                      value: waterReserve == null
                          ? '—'
                          : (waterReserve ? 'Reserve' : 'OK'),
                      valueColor: waterReserve == true ? Colors.red : null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "Last updated: ${formatTimestamp(timestamp)}",
                  style: const TextStyle(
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
}

class _MetricBox extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final Color? valueColor;

  const _MetricBox({
    required this.title,
    required this.value,
    this.unit = '',
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: PlantSearchCard.heightSpacing),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: PlantSearchCard.heightSpacing),
        Text(
          unit.isEmpty ? value : '$value $unit',
          style: TextStyle(
            fontSize: 16,
            color: valueColor ?? Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class AgrosmartList extends StatelessWidget {
  final List<OwnedAgrosmart> agrosmarts;
  final Future<void> Function() onRefresh;
  final bool Function() isLoading;
  final Future<dynamic> Function(String macAddress) getMetrics;
  final Future<void> Function(
    OwnedAgrosmart agrosmart,
    BuildContext context,
    Map<String, dynamic>? latestDetection,
  )
  onAgrosmartTap;
  final Future<bool> Function(OwnedAgrosmart agrosmart, BuildContext context)
  onDeleteAgrosmart;

  const AgrosmartList({
    super.key,
    required this.agrosmarts,
    required this.onRefresh,
    required this.isLoading,
    required this.getMetrics,
    required this.onAgrosmartTap,
    required this.onDeleteAgrosmart,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      // Only the start of a pull is blocked: ignoring the other notifications
      // would leave a pull already started stuck on the screen
      notificationPredicate: (notification) =>
          notification.depth == 0 &&
          !(notification is ScrollStartNotification && isLoading()),
      onRefresh: () {
        debugPrint("Refreshing plants...");
        return onRefresh();
      },
      child: ListView.builder(
        itemCount: agrosmarts.length,
        itemBuilder: (context, index) {
          final agrosmart = agrosmarts[index];
          return FutureBuilder(
            // Items are built by index: without a key, after a deletion the
            // state and the metrics of an agrosmart would go to the next one
            key: ValueKey(agrosmart.macAddress),
            future: getMetrics(agrosmart.macAddress),
            builder: (context, snapshot) {
              // During a refresh the snapshot still has the previous metrics,
              // so they stay visible until the new ones arrive
              final metrics = snapshot.data;
              if (metrics == null &&
                  snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  child: const Center(child: CircularProgressIndicator()),
                );
              }

              Map<String, dynamic>? latestDetection;
              if (metrics is List) {
                final detections = metrics
                    .whereType<Map<String, dynamic>>()
                    .toList();
                if (detections.isNotEmpty) {
                  latestDetection = detections.first;
                }
              }

              // Observer: the item builders aren't tracked by any other one
              return Observer(
                builder: (_) => Dismissible(
                  key: ValueKey(agrosmart.macAddress),
                  direction: hasPermission(Permission.agrosmartDelete)
                      ? DismissDirection.endToStart
                      : DismissDirection.none,
                  confirmDismiss: (direction) async {
                    var confirmed = false;
                    final name =
                        agrosmart.alias ??
                        ("${agrosmart.macAddress.substring(8, 12)}-${agrosmart.plant.name}");
                    await showAlert(
                      context,
                      title: 'Agrosmart deletion',
                      message: 'Are you sure you want to delete ${name}?',
                      confirmText: 'Yes',
                      cancelText: 'No',
                      onProceed: () => confirmed = true,
                      onCancel: () {},
                    );
                    return confirmed;
                  },
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) async {
                    await onDeleteAgrosmart(agrosmart, context);
                  },
                  child: InkWell(
                    onTap: () async {
                      await onAgrosmartTap(agrosmart, context, latestDetection);
                    },
                    child: _AgrosmartMetricsCard(
                      metrics: latestDetection,
                      agrosmart: agrosmart,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
