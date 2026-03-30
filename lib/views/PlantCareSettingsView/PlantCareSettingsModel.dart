import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PlantDetails {
  final int soilMoisture;
  final int targetHumidity;
  final int lightIntensity;
  final double temperatureMin;
  final double temperatureMax;
  final int lightDuration;
  final String lightColor;
  final bool isTimeBasedIrrigationEnabled;
  final int? irrigationFrequency; // Hours between irrigations
  final int? irrigationDuration; // Minutes per irrigation
  final bool enableDaytimeIrrigation;

  PlantDetails({
    required this.soilMoisture,
    required this.targetHumidity,
    required this.lightIntensity,
    required this.temperatureMin,
    required this.temperatureMax,
    required this.lightDuration,
    required this.lightColor,
    required this.isTimeBasedIrrigationEnabled,
    required this.irrigationFrequency,
    required this.irrigationDuration,
    required this.enableDaytimeIrrigation,
  });

  Map<String, dynamic> toJson() {
    return {
      'soilMoisture': soilMoisture,
      'targetHumidity': targetHumidity,
      'lightIntensity': lightIntensity,
      'temperatureMin': temperatureMin,
      'temperatureMax': temperatureMax,
      'lightDuration': lightDuration,
      'lightColor': lightColor,
      'isTimeBasedIrrigationEnabled': isTimeBasedIrrigationEnabled,
      'wateringFrequency': irrigationFrequency,
      'wateringDuration': irrigationDuration,
      'enableDaytimeIrrigation': enableDaytimeIrrigation,
    };
  }
}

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
