import 'package:agromate_mobile_app/views/AgrosmartDetail/AgrosmartDetailModel.dart';
import 'package:agromate_mobile_app/views/AgrosmartDetail/AgrosmartDetailProvider.dart';
import 'package:agromate_mobile_app/views/HomePage/HomePageModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils.dart';
import '../MainUI/MainUI.dart';
import '../PlantCareSettingsView/PlantCareSettingsView.dart';

class AgrosmartDetailViewModel {
  final AgrosmartDetailModel _model = AgrosmartDetailModel();
  final AgrosmartDetailProvider _provider = AgrosmartDetailProvider();
  final SharedPreferencesAsync _prefs = Get.find();
  final OwnedAgrosmart agrosmart;

  AgrosmartDetailViewModel({required this.agrosmart});

  Future<void> loadMetricsHistory() async {
    final data = await _provider.getAgrosmartMetrics(
      agrosmart.macAddress,
      _prefs,
    );

    if (data == null) {
      _model.setMetrics([]);
      return;
    }

    final metrics = data
        .whereType<Map<String, dynamic>>()
        .map(AgrosmartMetric.fromAvgJson)
        .toList();

    _model.setMetrics(metrics);
  }

  List<AgrosmartMetric> get metrics => _model.metrics;

  AgrosmartMetric? get latestMetric => _model.latestMetric;

  int _actionDuration = 1;

  void controlAgrosmart(bool hydrate) {
    final action = hydrate ? "Hydration" : "Humidification";
    final verb = hydrate ? "hydrate" : "humidify";
    final TextEditingController controller = TextEditingController(
      text: "$_actionDuration",
    );

    Get.defaultDialog(
      title: "Start $action",
      content: Column(
        children: [
          Text("How many minutes do you want to $verb?"),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            onChanged: (value) {
              _actionDuration = int.tryParse(value) ?? 0;
            },
          ),
        ],
      ),
      textConfirm: "Start",
      textCancel: "Cancel",
      onConfirm: () async {
        bool success;

        if (hydrate) {
          success = await _provider.startHydration(
            agrosmart.macAddress,
            _actionDuration,
            _prefs,
          );
        } else {
          success = await _provider.startHumidification(
            agrosmart.macAddress,
            _actionDuration,
            _prefs,
          );
        }

        if (success) {
          showMessageDialogCallback(
            "$action Started",
            "$action started successfully for $_actionDuration minutes!",
            () {
              // Close both dialog
              Get.back();
              Get.back();
            },
          );
        } else {
          showMessageDialogCallback(
            "$action Failed",
            "Failed to start ${action.toLowerCase()}. Please try again.",
            () {
              Get.back(); // Close the message dialog
            },
          );
        }
      },
      onCancel: () {
        _actionDuration = 1; // Reset to default if cancelled
      },
    );
  }

  Future<void> deleteAgrosmart() async {
    confirmDialog(
      "Agrosmart deletion",
      "Are you sure to delete this Agrosmart?",
      () async {
        final success = await _provider.deleteAgrosmart(
          agrosmart.macAddress,
          _prefs,
        );
        if (success) {
          showMessageDialogCallback(
            "Agrosmart deletion",
            "Agrosmart deleted successfully!",
            () {
              Get.to(() => MainUI());
            },
          );
        } else {
          showMessageDialogCallback(
            "Agrosmart deletion",
            "Failed to delete Agrosmart.",
            () {
              // Close the created dialogs
              Get.back();
              Get.back();
            },
          );
        }
      },
    );
  }

  Future<void> modifyAgrosmart() async {
    Get.to(
      () => PlantCareSettingsView(
        plant: agrosmart.plant,
        macAddress: agrosmart.macAddress,
        espPassword: "", // No need for password when modifying
      ),
    );
  }
}
