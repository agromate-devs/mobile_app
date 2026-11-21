import 'package:flutter/material.dart' hide Action;
import 'package:mobx/mobx.dart';

part 'plant_editor_model.g.dart';

class PlantEditorModel = _PlantEditorModel with _$PlantEditorModel;

abstract class _PlantEditorModel with Store {
  @observable
  String plantName = "";

  @observable
  String plantDescription = "";

  @observable
  String plantImage = "";

  @observable
  String imageCopyright = "";

  @observable
  int? soilMoistureThreshold = 55;

  @observable
  int targetHumidity = 70;

  @observable
  int lightIntensity = 8;

  @observable
  RangeValues temperatureRange = const RangeValues(18, 26);

  @observable
  String lightDuration = "09:00-17:00";

  @observable
  TimeOfDay lightStartTime = const TimeOfDay(hour: 9, minute: 0);

  @observable
  TimeOfDay lightEndTime = const TimeOfDay(hour: 17, minute: 0);

  @observable
  int irrigationFrequency = 12;

  @observable
  int waterQuantity = 100;

  @observable
  Color lightColor = Colors.white;

  @observable
  bool isTimeBasedIrrigationEnabled = false;

  @observable
  bool isTimeBasedHumidificationEnabled = false;

  @observable
  int humidificationFrequency = 12;

  @observable
  int humidificationDuration = 5;

  @observable
  int difficultyLevel = 1;

  @observable
  bool disableLight = false;

  @action
  void setPlantName(String value) => plantName = value;

  @action
  void setPlantDescription(String value) => plantDescription = value;

  @action
  void setImageCopyright(String value) => imageCopyright = value;

  @action
  void setSoilMoistureThreshold(int? value) => soilMoistureThreshold = value;

  @action
  void setTargetHumidity(int value) => targetHumidity = value;

  @action
  void setLightIntensity(int value) => lightIntensity = value;

  @action
  void setTemperatureRange(RangeValues value) => temperatureRange = value;

  @action
  void setLightDuration(String value) => lightDuration = value;

  @action
  void setLightStartTime(TimeOfDay value) => lightStartTime = value;

  @action
  void setLightEndTime(TimeOfDay value) => lightEndTime = value;

  @action
  void setIrrigationFrequency(int value) => irrigationFrequency = value;

  @action
  void setWaterQuantity(int value) => waterQuantity = value;

  @action
  void setLightColor(Color value) => lightColor = value;

  @action
  void setIsTimeBasedIrrigationEnabled(bool value) =>
      isTimeBasedIrrigationEnabled = value;

  @action
  void setIsTimeBasedHumidificationEnabled(bool value) =>
      isTimeBasedHumidificationEnabled = value;

  @action
  void setHumidificationFrequency(int value) => humidificationFrequency = value;

  @action
  void setHumidificationDuration(int value) => humidificationDuration = value;

  @action
  void setDifficultyLevel(int value) => difficultyLevel = value;

  @action
  void setPlantImage(String value) => plantImage = value;

  @action
  void setDisableLight(bool value) => disableLight = value;
}
