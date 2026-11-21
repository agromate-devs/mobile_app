import 'dart:convert';

import 'package:agromate/models/app_caches.dart';
import 'package:agromate/utils.dart';
import 'package:agromate/views/PlantEditor/plant_editor_model.dart';
import 'package:agromate/views/PlantEditor/plant_editor_repository.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/Plant.dart';
import '../../models/plant_details.dart';

const int _imageSizeLimit = 2000000; // 2MB - in bytes
final String _imageSizeLimitStr = (_imageSizeLimit / 1000000).toStringAsFixed(
  1,
); // 2.0MB - in MB

class PlantEditorViewModel {
  final PlantEditorModel _model = PlantEditorModel();
  final PlantEditorRepository _repository = PlantEditorRepository();
  Color _oldLightColor = Colors.white;
  String _oldLightDuration = "09:00-17:00";
  int _oldLightIntensity = 8;
  TimeOfDay _oldLightStartTime = const TimeOfDay(hour: 9, minute: 0);
  int _plantId = 0;
  String _originalImageName = "";
  bool _updatePlant = false;

  String get plantName => _model.plantName;

  String get plantDescription => _model.plantDescription;

  String get plantImage => _model.plantImage;

  String get imageCopyright => _model.imageCopyright;

  int get difficultyLevel => _model.difficultyLevel;

  int? get soilMoistureThreshold => _model.soilMoistureThreshold;

  int get targetHumidity => _model.targetHumidity;

  int get lightIntensity => _model.lightIntensity;

  RangeValues get temperatureRange => _model.temperatureRange;

  String get lightDuration => _model.lightDuration;

  TimeOfDay get lightStartTime => _model.lightStartTime;

  TimeOfDay get lightEndTime => _model.lightEndTime;

  int get irrigationFrequency => _model.irrigationFrequency;

  int get waterQuantity => _model.waterQuantity;

  Color get lightColor => _model.lightColor;

  bool get isTimeBasedIrrigationEnabled => _model.isTimeBasedIrrigationEnabled;

  bool get isTimeBasedHumidificationEnabled =>
      _model.isTimeBasedHumidificationEnabled;

  int get humidificationFrequency => _model.humidificationFrequency;

  int get humidificationDuration => _model.humidificationDuration;

  bool get disableLight => _model.disableLight;

  void setTemperatureRange(RangeValues value) {
    _model.setTemperatureRange(value);
  }

  // Light schedule saved when the light is disabled
  static const String disabledLightDuration = "00:00-00:00";

  String get lightDurationToSave => _model.disableLight
      ? disabledLightDuration
      : '${timeOfDayToString(_model.lightStartTime)}-${timeOfDayToString(_model.lightEndTime)}';

  void setLightColor(Color color) {
    if (_model.disableLight) {
      return;
    }
    _model.setLightColor(color);
  }

  void setLightStartTime(TimeOfDay value) {
    // Compensate in case of invalid input
    if (value.isAfter(_model.lightEndTime)) {
      _model.setLightEndTime(value.replacing(hour: value.hour + 1));
    }

    _model.setLightStartTime(value);
    final hourDiff = _model.lightEndTime.hour - _model.lightStartTime.hour;
    final minuteDiff =
        _model.lightEndTime.minute - _model.lightStartTime.minute;
    if (minuteDiff == 0) {
      _model.setLightDuration("$hourDiff h");
    } else {
      _model.setLightDuration("$hourDiff:$minuteDiff h");
    }
  }

  void setLightEndTime(TimeOfDay value) {
    if (value.isBefore(_model.lightStartTime)) {
      _model.setLightStartTime(value.replacing(hour: value.hour - 1));
    }

    _model.setLightEndTime(value);
    final hourDiff = _model.lightEndTime.hour - _model.lightStartTime.hour;
    final minuteDiff =
        _model.lightEndTime.minute - _model.lightStartTime.minute;

    if (minuteDiff == 0) {
      _model.setLightDuration("$hourDiff h");
    } else {
      _model.setLightDuration("$hourDiff:$minuteDiff h");
    }
  }

  void setLightIntensity(int value) {
    if (_model.disableLight) {
      return;
    }
    _model.setLightIntensity(value.toInt());
  }

  void setSoilMoisture(int value) {
    _model.setSoilMoistureThreshold(value.round());
  }

  void setSoilMoistureThreshold(int? value) {
    _model.setSoilMoistureThreshold(value);
  }

  void setTargetHumidity(int value) {
    _model.setTargetHumidity(value.round());
  }

  void toggleSoilThresholdIrrigation(bool value) {
    _model.setIsTimeBasedIrrigationEnabled(!value);
  }

  void toggleTimeBasedIrrigation(bool value) {
    _model.setIsTimeBasedIrrigationEnabled(value);
  }

  void setIrrigationFrequency(int value) {
    _model.setIrrigationFrequency(value.round());
  }

  void toggleHumidityThresholdHumidification(bool value) {
    _model.setIsTimeBasedHumidificationEnabled(!value);
  }

  void toggleTimeBasedHumidification(bool value) {
    _model.setIsTimeBasedHumidificationEnabled(value);
  }

  void setHumidificationFrequency(int value) {
    _model.setHumidificationFrequency(value.round());
  }

  void setHumidificationDuration(int value) {
    _model.setHumidificationDuration(value.round());
  }

  void setPlantName(String value) {
    _model.setPlantName(value);
  }

  void setPlantDescription(String value) {
    _model.setPlantDescription(value);
  }

  void setDisableLight(bool value) {
    _model.setDisableLight(value);
    if (value) {
      _oldLightColor = _model.lightColor;
      _oldLightDuration = _model.lightDuration;
      _oldLightIntensity = _model.lightIntensity;
      _oldLightStartTime = _model.lightStartTime;

      _model.setLightColor(Colors.transparent);
      _model.setLightDuration("00:00-00:00");
      _model.setLightIntensity(0);
    } else {
      _model.setLightColor(_oldLightColor);
      _model.setLightIntensity(_oldLightIntensity);
      _model.setLightStartTime(_oldLightStartTime);
      _model.setLightDuration(_oldLightDuration);
    }
  }

  // Restore the "Disable light" switch from a saved light duration, keeping
  // the default light values to fall back on when it gets turned off
  void restoreDisableLight(String savedLightDuration) {
    if (savedLightDuration != disabledLightDuration) return;
    _model.setDisableLight(true);
    _model.setLightColor(Colors.transparent);
    _model.setLightDuration(disabledLightDuration);
    _model.setLightIntensity(0);
  }

  void setPlantImage(BuildContext context) async {
    XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return;

    if (!context.mounted) return;
    CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: image.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      maxHeight: 256,
      maxWidth: 256,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 70,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Select a picture for the plant',
          toolbarColor: const Color(0xFF5CBB9A),
          toolbarWidgetColor: Colors.white,
          aspectRatioPresets: [CropAspectRatioPreset.square],
        ),
        IOSUiSettings(
          title: 'Select a picture for the plant',
          aspectRatioPresets: [CropAspectRatioPreset.square],
        ),
        WebUiSettings(context: context),
      ],
    );

    if (croppedFile == null) return;
    final bytes = await croppedFile.readAsBytes();

    if (bytes.length > _imageSizeLimit) {
      if (!context.mounted) return;
      await showAlert(
        context,
        title: "Image too large",
        message: "Please select an image smaller than ${_imageSizeLimitStr}MB.",
      );
      return;
    }
    _model.setPlantImage(base64Encode(bytes));
  }

  Future<void> setPlant(Plant? plant) async {
    if (plant == null) return;
    _plantId = plant.id;
    _originalImageName = plant.image;
    _model.setPlantName(plant.name);
    _model.setPlantDescription(plant.description);

    final res = await PlantImageRepository.fetchImageWithAuth(plant.image);
    if (res == null) {
      _model.plantImage = "";
    } else {
      _model.plantImage = base64Encode(res);
    }

    _model.imageCopyright = plant.imageCopyright;
    _model.difficultyLevel = plant.difficultyLevel;
    _model.setTargetHumidity(plant.details.targetHumidity);
    _model.setLightIntensity(plant.details.lightIntensity);
    setLightStartTime(const TimeOfDay(hour: 9, minute: 0));
    _model.setLightColor(Color(plant.details.lightColor));
    _model.setIsTimeBasedIrrigationEnabled(
      plant.details.isTimeBasedIrrigationEnabled,
    );
    _model.setSoilMoistureThreshold(plant.details.soilMoisture);
    _model.setTemperatureRange(
      RangeValues(
        plant.details.temperatureMin.toDouble(),
        plant.details.temperatureMax.toDouble(),
      ),
    );
    _model.setIrrigationFrequency(plant.details.wateringFrequency ?? 5);
    _model.setWaterQuantity(plant.details.waterQuantity ?? 100);
    _model.setIsTimeBasedHumidificationEnabled(
      plant.details.isTimeBasedHumidificationEnabled,
    );
    _model.setHumidificationFrequency(
      plant.details.humidificationFrequency ?? 12,
    );
    _model.setHumidificationDuration(plant.details.humidificationDuration ?? 5);
    restoreDisableLight(plant.details.lightDuration);

    _updatePlant = true;
  }

  void addPlantToDatabase(BuildContext context) async {
    if (_model.plantImage == "") {
      if (!context.mounted) return;
      await showAlert(
        context,
        title: "No image selected",
        message:
            "Please select an image for the plant before adding it to the database.",
      );
      return;
    }

    Plant newPlant = Plant(
      id: _updatePlant ? _plantId : 0,
      name: _model.plantName,
      description: _model.plantDescription,
      image: _model.plantImage,
      imageCopyright: _model.imageCopyright,
      difficultyLevel: _model.difficultyLevel,
      details: PlantDetails(
        targetHumidity: _model.targetHumidity,
        lightIntensity: _model.lightIntensity,
        lightDuration: lightDurationToSave,
        lightColor: _model.lightColor.toARGB32(),
        isTimeBasedIrrigationEnabled: _model.isTimeBasedIrrigationEnabled,
        soilMoisture: _model.isTimeBasedIrrigationEnabled
            ? null
            : _model.soilMoistureThreshold,
        temperatureMin: _model.temperatureRange.start,
        temperatureMax: _model.temperatureRange.end,
        wateringFrequency: _model.isTimeBasedIrrigationEnabled
            ? _model.irrigationFrequency
            : null,
        waterQuantity: _model.waterQuantity,
        isTimeBasedHumidificationEnabled:
            _model.isTimeBasedHumidificationEnabled,
        humidificationFrequency: _model.isTimeBasedHumidificationEnabled
            ? _model.humidificationFrequency
            : null,
        humidificationDuration: _model.isTimeBasedHumidificationEnabled
            ? _model.humidificationDuration
            : null,
      ),
    );

    final result = _updatePlant
        ? await _repository.updatePlant(newPlant)
        : await _repository.addNewPlant(newPlant);

    final pastTenseAction = _updatePlant ? "updated" : "added";
    final ingAction = _updatePlant ? "updating" : "adding";

    if (result) {
      // The image may have changed while keeping the same name on the server
      if (_updatePlant) {
        GetIt.instance<PlantImageCache>().invalidate(_originalImageName);
      }
      if (!context.mounted) return;
      showAlert(
        context,
        title: "Plant $pastTenseAction successfully",
        message: "The new plant has been $pastTenseAction to the database.",
        onProceed: () {
          Navigator.of(context).pop(true);
        },
      );
    } else {
      if (!context.mounted) return;
      showAlert(
        context,
        title: "Error $ingAction plant",
        message:
            "An error occurred while $ingAction the plant. Please try again.",
        onProceed: () {
          Navigator.of(context).pop();
        },
      );
    }
  }

  void setPlantImageCopyright(String value) {
    _model.imageCopyright = value;
  }

  void setDifficultyLevel(int value) {
    _model.setDifficultyLevel(value);
  }

  void setWaterQuantity(int value) {
    _model.setWaterQuantity(value);
  }
}
