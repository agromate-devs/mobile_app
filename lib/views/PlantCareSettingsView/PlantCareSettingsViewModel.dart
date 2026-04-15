import 'package:agromate_mobile_app/models/Plant.dart';
import 'package:agromate_mobile_app/utils.dart';
import 'package:agromate_mobile_app/views/MainUI/MainUI.dart';
import 'package:agromate_mobile_app/views/PlantCareSettingsView/PlantCareProvider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/PlantDetails.dart';
import '../SearchPage/SearchPageView.dart';
import 'PlantCareSettingsModel.dart';

class PlantCareSettingsViewModel {
  final PlantCareSettingsModel model = PlantCareSettingsModel();
  final _username = ''.obs;
  final PlantCareProvider plantCareProvider = PlantCareProvider();
  final Plant plant;
  final String macAddress;
  final String espPassword;
  final SharedPreferencesAsync prefs = Get.find();

  PlantCareSettingsViewModel({
    required this.plant,
    required this.macAddress,
    required this.espPassword,
  }) {
    fetchUsername();
    setDefaultValues();
  }

  void fetchUsername() async {
    final SharedPreferencesAsync prefs = Get.find();
    final token = await getToken(prefs);
    if (token != null) {
      _username.value = getUsername(token);
    }
  }

  String get username => _username.value;

  void goBack() {
    // In case of update just go back
    if (espPassword == "") {
      Get.back();
    } else {
      Get.to(() => SearchPageView());
    }
  }

  void setDefaultValues() {
    final details = plant.details;

    model.setTargetHumidity(details.targetHumidity);
    model.setSoilMoisture(details.soilMoisture);
    model.setLightIntensity(details.lightIntensity);
    model.setTemperatureRange(
      RangeValues(details.temperatureMin, details.temperatureMax),
    );
    model.setLightDuration(details.lightDuration);
    print("Light Color: ${details.lightColor}");
    model.setLightColor(plant.getLightColor().color);
    model.setIsTimeBasedIrrigationEnabled(details.isTimeBasedIrrigationEnabled);
    model.setIrrigationFrequency(details.wateringFrequency ?? 0);
    model.setIrrigationDuration(details.wateringDuration ?? 0);
    model.setEnableDaytimeIrrigation(details.enableDaytimeIrrigation);
  }

  void setSoilMoisture(double value) {
    model.setSoilMoisture(value.round());
  }

  void setTargetHumidity(double value) {
    model.setTargetHumidity(value.round());
  }

  void setLightIntensity(double value) {
    model.setLightIntensity(value.round());
  }

  void setTemperatureRange(RangeValues value) {
    model.setTemperatureRange(value);
  }

  void setLightDuration(double value) {
    model.setLightDuration(value.round());
  }

  void setLightColor(Color value) {
    model.setLightColor(value);
  }

  void toggleSoilThresholdIrrigation(bool value) {
    model.setIsTimeBasedIrrigationEnabled(!value);
  }

  void toggleTimeBasedIrrigation(bool value) {
    model.setIsTimeBasedIrrigationEnabled(value);
  }

  void setIrrigationDuration(double value) {
    model.setIrrigationDuration(value.round());
  }

  void setIrrigationFrequency(double value) {
    model.setIrrigationFrequency(value.round());
  }

  void toggleDaytimeIrrigation(bool value) {
    model.setEnableDaytimeIrrigation(value);
  }

  void applyChanges() async {
    if (model.targetHumidity.value == 0) {
      showMessageDialogCallback(
        "Invalid Settings",
        "Target humidity cannot be zero. Please adjust the settings and try again.",
        () {
          Get.back(); // close dialog
        },
      );
      return;
    }
    final plantDetails = PlantDetails(
      soilMoisture: model.soilMoistureThreshold.value,
      targetHumidity: model.targetHumidity.value,
      lightIntensity: model.lightIntensity.value,
      temperatureMin: model.temperatureRange.value.start,
      temperatureMax: model.temperatureRange.value.end,
      lightDuration: model.lightDuration.value,
      lightColor: model.lightColor.value.toARGB32(),
      isTimeBasedIrrigationEnabled: model.isTimeBasedIrrigationEnabled.value,
      wateringFrequency: model.isTimeBasedIrrigationEnabled.value
          ? model.irrigationFrequency.value
          : null,
      wateringDuration: model.isTimeBasedIrrigationEnabled.value
          ? model.irrigationDuration.value
          : null,
      enableDaytimeIrrigation: model.enableDaytimeIrrigation.value,
    );
    plant.details = plantDetails;

    debugPrint("ESP Password $espPassword");

    if (espPassword == "") {
      await plantCareProvider.updateAgrosmart(macAddress, plantDetails, prefs);
    } else {
      await plantCareProvider.registerAgrosmart(
        macAddress,
        espPassword,
        plant.id.toString(),
        plantDetails,
        prefs,
      );
    }

    // Here we could make an API call to save settings
    showMessageDialogCallback(
      "Settings Applied",
      "Your plant care settings have been successfully updated.",
      () {
        Get.back(); // close dialog
        Get.offAll(() => MainUI());
      },
    );
  }
}
