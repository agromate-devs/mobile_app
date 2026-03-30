import 'package:agromate_mobile_app/models/Plant.dart';
import 'package:agromate_mobile_app/utils.dart';
import 'package:agromate_mobile_app/views/MainUI/MainUI.dart';
import 'package:agromate_mobile_app/views/PlantCareSettingsView/PlantCareProvider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'PlantCareSettingsModel.dart';

class PlantCareSettingsViewModel {
  final PlantCareSettingsModel model = PlantCareSettingsModel();
  final _username = ''.obs;
  final PlantCareProvider plantCareProvider = PlantCareProvider();
  final Plant plant;
  final String uuid;
  final String espPassword;
  final SharedPreferencesAsync prefs = Get.find();

  PlantCareSettingsViewModel({
    required this.plant,
    required this.uuid,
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

  void setDefaultValues() {
    model.setTargetHumidity(plant.humidity.toInt());
    model.setSoilMoisture(
      plant.drynessThreshold == null ? 50 : plant.drynessThreshold!,
    );
    model.setLightIntensity(
      plant.lightIntensity == null ? 8 : plant.lightIntensity!,
    );
    model.setTemperatureRange(
      RangeValues(
        plant.temperatureMin.toDouble(),
        plant.temperatureMax.toDouble(),
      ),
    );
    model.setLightDuration(
      plant.lightDuration == null ? 8 : plant.lightDuration!,
    );
    model.setLightColor(plant.getLightColor());
    model.setIsTimeBasedIrrigationEnabled(plant.wateringIfDry!);
    model.setIrrigationDuration(
      plant.wateringFrequency == null ? 10 : plant.wateringFrequency!,
    );
    model.setEnableDaytimeIrrigation(plant.wateringAtLight!);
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

  void toggleTimeBasedIrrigation(bool value) {
    model.setIsTimeBasedIrrigationEnabled(value);
  }

  void setIrrigationDuration(double value) {
    model.setIrrigationDuration(value.round());
  }

  void toggleDaytimeIrrigation(bool value) {
    model.setEnableDaytimeIrrigation(value);
  }

  void applyChanges() {
    final plantDetails = PlantDetails(
      soilMoisture: model.soilMoistureThreshold.value,
      targetHumidity: model.targetHumidity.value,
      lightIntensity: model.lightIntensity.value,
      temperatureMin: model.temperatureRange.value.start,
      temperatureMax: model.temperatureRange.value.end,
      lightDuration: model.lightDuration.value,
      lightColor:
          '#${model.lightColor.value.value.toRadixString(16).padLeft(8, '0').substring(2)}',
      isTimeBasedIrrigationEnabled: model.isTimeBasedIrrigationEnabled.value,
      irrigationDuration: model.irrigationDuration.value,
      enableDaytimeIrrigation: model.enableDaytimeIrrigation.value,
    );

    debugPrint("ESP Password $espPassword");

    plantCareProvider.registerAgrosmart(
      username,
      uuid,
      espPassword,
      plant.id.toString(),
      plantDetails,
      prefs,
    );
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
