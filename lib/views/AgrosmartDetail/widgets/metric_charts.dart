import 'package:agromate/models/agrosmart_metrics.dart';
import 'package:agromate/utils.dart';
import 'package:flutter/material.dart';

import 'line_bar_chart.dart';

class MetricChartCard extends StatelessWidget {
  final String title;
  final String unit;
  final Color color;
  final List<AgrosmartMetric> metrics;
  final double Function(AgrosmartMetric metric) selector;

  const MetricChartCard({
    super.key,
    required this.title,
    required this.unit,
    required this.color,
    required this.metrics,
    required this.selector,
  });

  @override
  Widget build(BuildContext context) {
    final ordered = metrics.reversed.toList();
    final points = ordered.map(selector).toList();
    final labels = {
      for (int i = 0; i < ordered.length; i++)
        i.toDouble(): formatTimestamp(
          ordered[i].time.toString(),
          shortTimestamp: true,
        ),
    };

    return Container(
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
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF1E3A5F),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 140,
            child: LineBarChart(values: points, color: color, titles: labels),
          ),
        ],
      ),
    );
  }
}

class MetricCharts extends StatelessWidget {
  static const double verticalSpacing = 16;

  final Future<List<AgrosmartMetric>> metricsHistory;

  const MetricCharts({super.key, required this.metricsHistory});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: metricsHistory,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 8),
                Text('Loading charts...'),
              ],
            ),
          );
        }
        if (snapshot.hasError) {
          debugPrint('Error loading metrics: ${snapshot.error}');
          return const SizedBox.shrink();
        }

        final metrics = snapshot.data!;
        if (metrics.isEmpty) {
          return const Center(
            child: Text('No metrics available for this plant yet.'),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Column(
            children: [
              MetricChartCard(
                title: 'Mean Temperature (last 5 days)',
                unit: '°C',
                color: const Color(0xFFE57373),
                metrics: metrics,
                selector: (item) => item.temperature,
              ),
              const SizedBox(height: verticalSpacing),
              MetricChartCard(
                title: 'Mean Humidity (last 5 days)',
                unit: '%',
                color: const Color(0xFF64B5F6),
                metrics: metrics,
                selector: (item) => item.humidity,
              ),
              const SizedBox(height: verticalSpacing),
              MetricChartCard(
                title: 'Mean Soil moisture (last 5 days)',
                unit: '%',
                color: const Color(0xFF64B5F6),
                metrics: metrics,
                selector: (item) => item.soilMoisture,
              ),
            ],
          ),
        );
      },
    );
  }
}
