import 'package:agromate/models/Plant.dart';
import 'package:agromate/models/app_caches.dart';
import 'package:agromate/utils.dart';
import 'package:agromate/views/MainUI/main_ui.dart';
import 'package:agromate/views/MainUI/main_ui_view_model.dart';
import 'package:agromate/views/PlantCareSettings/plant_care_repository.dart';
import 'package:agromate/views/PlantEditor/plant_editor_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../models/plant_details.dart';

class PlantCareSettingsViewModel extends PlantEditorViewModel {
  final String _username;
  final PlantCareRepository plantCareRepository = PlantCareRepository();
  final Plant plant;
  final String macAddress;
  final String espPassword;

  PlantCareSettingsViewModel({
    required this.plant,
    required this.macAddress,
    required this.espPassword,
    required String username,
  }) : _username = username {
    setDefaultValues();
  }

  String get username => _username;

  void goBack(BuildContext context) {
    showAlert(
      context,
      title: "Are you sure?",
      message:
          "You have unsaved changes. Are you sure you want to go back? You will need to reset your agrosmart to pair it again.",
      onProceed: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => MainUI(initialIndex: MainUIPage.search),
          ),
          (route) => false,
        ); // Navigate to SearchView and remove all previous routes to avoid go back to pairing
      },
      onCancel: () {},
    );
  }

  TimeOfDay _stringToDate(String input) {
    List<String> splitDate = input.split(":");
    return TimeOfDay(
      hour: int.parse(splitDate[0]),
      minute: int.parse(splitDate[1]),
    );
  }

  void setDefaultValues() {
    final details = plant.details;

    setTargetHumidity(details.targetHumidity);
    setSoilMoistureThreshold(details.soilMoisture);
    setTemperatureRange(
      RangeValues(details.temperatureMin, details.temperatureMax),
    );
    toggleTimeBasedIrrigation(details.isTimeBasedIrrigationEnabled);
    setIrrigationFrequency(details.wateringFrequency ?? 5);
    setWaterQuantity(details.waterQuantity ?? 100);
    toggleTimeBasedHumidification(details.isTimeBasedHumidificationEnabled);
    setHumidificationFrequency(details.humidificationFrequency ?? 12);
    setHumidificationDuration(details.humidificationDuration ?? 5);

    if (details.lightDuration == PlantEditorViewModel.disabledLightDuration) {
      restoreDisableLight(details.lightDuration);
      return;
    }

    List<String> parsedDate = details.lightDuration.split("-");
    setLightIntensity(details.lightIntensity);
    setLightStartTime(_stringToDate(parsedDate[0]));
    setLightEndTime(_stringToDate(parsedDate[1]));
    setLightColor(plant.getLightColor().value);
  }

  Future<void> applyChanges(BuildContext context) async {
    if (targetHumidity == 0) {
      await showAlert(
        context,
        title: "Invalid Settings",
        message:
            "Target humidity cannot be zero. Please adjust the settings and try again.",
      );
      return;
    }
    final plantDetails = PlantDetails(
      soilMoisture: soilMoistureThreshold,
      targetHumidity: targetHumidity,
      lightIntensity: lightIntensity,
      temperatureMin: temperatureRange.start,
      temperatureMax: temperatureRange.end,
      lightDuration: lightDurationToSave,
      lightColor: lightColor.toARGB32(),
      isTimeBasedIrrigationEnabled: isTimeBasedIrrigationEnabled,
      wateringFrequency: isTimeBasedIrrigationEnabled
          ? irrigationFrequency
          : null,
      waterQuantity: waterQuantity,
      isTimeBasedHumidificationEnabled: isTimeBasedHumidificationEnabled,
      humidificationFrequency: isTimeBasedHumidificationEnabled
          ? humidificationFrequency
          : null,
      humidificationDuration: isTimeBasedHumidificationEnabled
          ? humidificationDuration
          : null,
    );
    plant.details = plantDetails;

    debugPrint("ESP Password $espPassword");

    var result = false;
    var action = "";
    var ingAction = "";

    if (espPassword == "") {
      result = await plantCareRepository.updateAgrosmart(
        macAddress,
        plantDetails,
      );
      action = "updated";
      ingAction = "updating";
    } else {
      result = await plantCareRepository.registerAgrosmart(
        macAddress,
        espPassword,
        plant.id.toString(),
        plantDetails,
      );
      plant.details = plantDetails;
      if (result) {
        GetIt.instance<AgrosmartsCache>().invalidate(agrosmartsCacheKey);
      }
      action = "added";
      ingAction = "adding";
    }

    if (!context.mounted) return;

    if (result) {
      await showAlert(
        context,
        title: "Settings Applied",
        message: "Your plant care settings have been successfully $action.",
        onProceed: () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const MainUI()),
            (route) => false,
          );
        },
      );
    } else {
      await showAlert(
        context,
        title: "Error while $ingAction settings",
        message:
            "An error occurred while $ingAction the agrosmart. Please try again.",
        onProceed: () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const MainUI()),
            (route) => false,
          );
        },
      );
    }
  }
}
