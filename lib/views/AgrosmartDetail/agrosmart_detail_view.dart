import 'package:agromate/models/owned_agrosmart.dart';
import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/utils.dart';
import 'package:agromate/views/AgrosmartDetail/agrosmart_detail_view_model.dart';
import 'package:agromate/widgets/permission_gate.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'widgets/action_buttons.dart';
import 'widgets/latest_detection.dart';
import 'widgets/metric_charts.dart';
import 'widgets/plant_info.dart';

class AgrosmartDetailView extends StatelessWidget {
  final Map<String, dynamic>? latestDetection;
  final AgrosmartDetailViewModel _viewModel;

  // Hold the metrics history and plant image to avoid reloading them
  // on every build (for agromate predictive back gesture in Android <14).
  late final Future<Uint8List?> plantImage;
  static const double verticalSpacing = 16.0;

  AgrosmartDetailView({
    super.key,
    required OwnedAgrosmart agrosmart,
    this.latestDetection,
  }) : _viewModel = AgrosmartDetailViewModel(agrosmart: agrosmart) {
    plantImage = PlantImageRepository.fetchImageWithAuth(_viewModel.plantImage);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // The system back goes through goBack too, so the Home gets the result
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          _viewModel.goBack(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => _viewModel.goBack(context),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    PlantInfo(
                      plantName: _viewModel.plantName,
                      macAddress: _viewModel.macAddress,
                      plantImage: plantImage,
                    ),
                    const SizedBox(height: verticalSpacing),
                    LatestDetection(detection: latestDetection),
                    const SizedBox(height: verticalSpacing),
                    PermissionGate(
                      permission: Permission.agrosmartMetricsRead,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: verticalSpacing),
                        child: MetricCharts(
                          metricsHistory: _viewModel.loadMetricsHistory(
                            context,
                          ),
                        ),
                      ),
                    ),
                    ActionButtons(
                      onHydrate: () =>
                          _viewModel.controlAgrosmart(true, context),
                      onHumidify: () =>
                          _viewModel.controlAgrosmart(false, context),
                      onModify: () async => _viewModel.modifyAgrosmart(context),
                      onChangeAlias: () async =>
                          _viewModel.changeAlias(context),
                      onSystemInfo: () async =>
                          _viewModel.showSystemInfo(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
