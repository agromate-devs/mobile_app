class PlantDetails {
  final int? soilMoisture;
  final int targetHumidity;
  final int lightIntensity;
  final double temperatureMin;
  final double temperatureMax;
  final String lightDuration;
  final int lightColor;
  final bool isTimeBasedIrrigationEnabled;
  final int? wateringFrequency; // Hours between irrigation
  final int? waterQuantity; // in ml
  final bool isTimeBasedHumidificationEnabled;
  final int? humidificationFrequency; // Hours between humidification
  final int? humidificationDuration; // in minutes

  PlantDetails({
    required this.soilMoisture,
    required this.targetHumidity,
    required this.lightIntensity,
    required this.temperatureMin,
    required this.temperatureMax,
    required this.lightDuration,
    required this.lightColor,
    required this.isTimeBasedIrrigationEnabled,
    required this.wateringFrequency,
    required this.waterQuantity,
    required this.isTimeBasedHumidificationEnabled,
    required this.humidificationFrequency,
    required this.humidificationDuration,
  });

  Map<String, dynamic> toJson() {
    return {
      'soilMoisture': isTimeBasedIrrigationEnabled ? null : soilMoisture,
      'targetHumidity': targetHumidity,
      'lightIntensity': lightIntensity,
      'temperatureMin': temperatureMin,
      'temperatureMax': temperatureMax,
      'lightDuration': lightDuration,
      'lightColor': lightColor,
      'isTimeBasedIrrigationEnabled': isTimeBasedIrrigationEnabled,
      'wateringFrequency': isTimeBasedIrrigationEnabled
          ? wateringFrequency
          : null,
      'waterQuantity': waterQuantity,
      'isTimeBasedHumidificationEnabled': isTimeBasedHumidificationEnabled,
      'humidificationFrequency': isTimeBasedHumidificationEnabled
          ? humidificationFrequency
          : null,
      'humidificationDuration': isTimeBasedHumidificationEnabled
          ? humidificationDuration
          : null,
    };
  }

  factory PlantDetails.fromJson(Map<String, dynamic> json) {
    return PlantDetails(
      soilMoisture: json['soilMoisture'],
      targetHumidity: json['targetHumidity'],
      lightIntensity: json['lightIntensity'],
      temperatureMin: double.parse(json["temperatureMin"].toString()),
      temperatureMax: double.parse(json["temperatureMax"].toString()),
      lightDuration: json['lightDuration']?.toString() ?? '09:00-17:00',
      lightColor: int.parse(json['lightColor']),
      // Plants from /plants don't have the flag: deduce it from the frequency
      isTimeBasedIrrigationEnabled:
          json['isTimeBasedIrrigationEnabled'] ??
          json['wateringFrequency'] != null,
      wateringFrequency: json['wateringFrequency'],
      waterQuantity: json['waterQuantity'],
      // Plants from /plants don't have the flag: deduce it from the frequency
      isTimeBasedHumidificationEnabled:
          json['isTimeBasedHumidificationEnabled'] ??
          json['humidificationFrequency'] != null,
      humidificationFrequency: json['humidificationFrequency'],
      humidificationDuration: json['humidificationDuration'],
    );
  }
}
