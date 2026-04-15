class PlantDetails {
  final int soilMoisture;
  final int targetHumidity;
  final int lightIntensity;
  final double temperatureMin;
  final double temperatureMax;
  final int lightDuration;
  final int lightColor;
  final bool isTimeBasedIrrigationEnabled;
  final int? wateringFrequency; // Hours between irrigations
  final int? wateringDuration; // Minutes per irrigation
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
    required this.wateringFrequency,
    required this.wateringDuration,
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
      'wateringFrequency': wateringFrequency,
      'wateringDuration': wateringDuration,
      'enableDaytimeIrrigation': enableDaytimeIrrigation,
    };
  }

  factory PlantDetails.fromJson(Map<String, dynamic> json) {
    return PlantDetails(
      soilMoisture: json['soilMoisture'],
      targetHumidity: json['targetHumidity'],
      lightIntensity: json['lightIntensity'],
      temperatureMin: json["temperatureMin"],
      temperatureMax: json["temperatureMax"],
      lightDuration: json['lightDuration'],
      lightColor: int.parse(json['lightColor']),
      isTimeBasedIrrigationEnabled:
          json['isTimeBasedIrrigationEnabled'] ?? false,
      wateringFrequency: json['wateringFrequency'],
      wateringDuration: json['wateringDuration'],
      enableDaytimeIrrigation: json['enableDaytimeIrrigation'] ?? true,
    );
  }
}
