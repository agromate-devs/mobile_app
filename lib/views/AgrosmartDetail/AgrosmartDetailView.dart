import 'package:agromate_mobile_app/utils.dart';
import 'package:agromate_mobile_app/views/AgrosmartDetail/AgrosmartDetailModel.dart';
import 'package:agromate_mobile_app/views/AgrosmartDetail/AgrosmartDetailViewModel.dart';
import 'package:agromate_mobile_app/views/HomePage/HomePageModel.dart';
import 'package:agromate_mobile_app/widgets/AgromateButton.dart';
import 'package:agromate_mobile_app/widgets/PlantCard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/LineBarChart.dart';

class AgrosmartDetailView extends StatefulWidget {
  final OwnedAgrosmart agrosmart;

  const AgrosmartDetailView({super.key, required this.agrosmart});

  @override
  State<AgrosmartDetailView> createState() => _AgrosmartDetailViewState();
}

class _AgrosmartDetailViewState extends State<AgrosmartDetailView> {
  late final AgrosmartDetailViewModel _viewModel;
  late final Future<void> _loadFuture;

  static const double verticalSpacing = 16.0;

  @override
  void initState() {
    super.initState();
    _viewModel = AgrosmartDetailViewModel(agrosmart: widget.agrosmart);
    _loadFuture = _viewModel.loadMetricsHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<void>(
              future: _loadFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  debugPrint('Error loading metrics: ${snapshot.error}');
                  return const Center(
                    child: Text('Unable to load metrics right now.'),
                  );
                }

                return Obx(() {
                  if (_viewModel.metrics.isEmpty) {
                    return const Center(
                      child: Text('No metrics available for this plant yet.'),
                    );
                  }

                  final latestMetric = _viewModel.latestMetric;
                  if (latestMetric == null) {
                    return const SizedBox.shrink();
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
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
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  '${PlantSearchCard.apiUrl}/plants/${_viewModel.agrosmart.plant.image}',
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 64,
                                      height: 64,
                                      color: Colors.grey.shade200,
                                      child: const Icon(
                                        Icons.local_florist,
                                        color: Colors.grey,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _viewModel.agrosmart.plant.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                        color: Color(0xFF1E3A5F),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Sensor: ${_viewModel.agrosmart.macAddress}',
                                      style: const TextStyle(
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: verticalSpacing),
                        Container(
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
                                  _MetricTile(
                                    label: 'Mean Temperature',
                                    value:
                                        '${latestMetric.temperature.toStringAsFixed(1)} °C',
                                    icon: Icons.device_thermostat,
                                  ),
                                  const SizedBox(width: 12),
                                  _MetricTile(
                                    label: 'Mean Humidity',
                                    value:
                                        '${latestMetric.humidity.toStringAsFixed(1)} %',
                                    icon: Icons.water_drop,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                // Remove hours and minutes from timestamp since it's always the same and not relevant for the user
                                'Updated: ${formatTimestamp(latestMetric.time.toString()).split(" ").first}',
                                style: const TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: verticalSpacing),
                        _MetricChartCard(
                          title: 'Mean Temperature (last week)',
                          unit: '°C',
                          color: const Color(0xFFE57373),
                          metrics: _viewModel.metrics,
                          selector: (item) => item.temperature,
                        ),
                        const SizedBox(height: verticalSpacing),
                        _MetricChartCard(
                          title: 'Mean Humidity (last week)',
                          unit: '%',
                          color: const Color(0xFF64B5F6),
                          metrics: _viewModel.metrics,
                          selector: (item) => item.humidity,
                        ),
                        const SizedBox(height: verticalSpacing),
                        AgromateButton(
                          text: "Hydrate Now",
                          icon: Icons.water_rounded,
                          onPressed: () {
                            _viewModel.controlAgrosmart(true);
                          },
                          color: Colors.blue,
                        ),
                        const SizedBox(height: verticalSpacing),
                        AgromateButton(
                          text: "Humidify Now",
                          icon: Icons.water_drop_rounded,
                          onPressed: () {
                            _viewModel.controlAgrosmart(false);
                          },
                          color: Colors.blue,
                        ),
                        const SizedBox(height: verticalSpacing),
                        AgromateButton(
                          text: "Modify",
                          icon: Icons.mode,
                          onPressed: () async {
                            await _viewModel.modifyAgrosmart();
                            // await _viewModel.deleteAgrosmart();
                          },
                          color: Color(0xFF2ECC71),
                        ),
                        const SizedBox(height: verticalSpacing),
                        AgromateButton(
                          text: "Delete",
                          icon: Icons.delete_forever_rounded,
                          onPressed: () async {
                            await _viewModel.deleteAgrosmart();
                          },
                          color: Colors.red,
                        ),
                        const SizedBox(height: verticalSpacing),
                      ],
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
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
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricChartCard extends StatelessWidget {
  final String title;
  final String unit;
  final Color color;
  final List<AgrosmartMetric> metrics;
  final double Function(AgrosmartMetric metric) selector;

  const _MetricChartCard({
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
    Map<double, String> labels;

    labels = {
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
