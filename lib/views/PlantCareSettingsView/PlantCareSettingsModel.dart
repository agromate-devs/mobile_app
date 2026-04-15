import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PlantCareSettingsModel {
  final RxInt soilMoistureThreshold = 55.obs;
  final RxInt targetHumidity = 70.obs;
  final RxInt lightIntensity = 8.obs;
  final Rx<RangeValues> temperatureRange = const RangeValues(18, 26).obs;
  final RxInt lightDuration = 8.obs;
  final RxInt irrigationFrequency = 12.obs;
  final RxInt irrigationDuration = 5.obs;
  final Rx<Color> lightColor = Colors.white.obs;
  final RxBool isTimeBasedIrrigationEnabled = false.obs;
  final RxBool enableDaytimeIrrigation = true.obs;

  void setSoilMoisture(int value) {
    soilMoistureThreshold.value = value;
  }

  void setTargetHumidity(int value) {
    targetHumidity.value = value;
  }

  void setLightIntensity(int value) {
    lightIntensity.value = value;
  }

  void setTemperatureRange(RangeValues value) {
    temperatureRange.value = value;
  }

  void setLightDuration(int value) {
    lightDuration.value = value;
  }

  void setLightColor(Color value) {
    lightColor.value = value;
  }

  void setIsTimeBasedIrrigationEnabled(bool value) {
    isTimeBasedIrrigationEnabled.value = value;
  }

  void setIrrigationDuration(int value) {
    irrigationDuration.value = value;
  }

  void setIrrigationFrequency(int value) {
    irrigationFrequency.value = value;
  }

  void setEnableDaytimeIrrigation(bool value) {
    enableDaytimeIrrigation.value = value;
  }
}
