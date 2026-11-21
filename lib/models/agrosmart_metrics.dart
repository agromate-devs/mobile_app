class AgrosmartMetric {
  final double temperature;
  final double humidity;
  final double soilMoisture;
  final String time;

  const AgrosmartMetric({
    required this.temperature,
    required this.humidity,
    required this.soilMoisture,
    required this.time,
  });

  factory AgrosmartMetric.fromJson(Map<String, dynamic> json) {
    return AgrosmartMetric(
      temperature: (json['temperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      soilMoisture: (json['soil_moisture'] as num).toDouble(),
      time: json['_time'].toString(),
    );
  }

  factory AgrosmartMetric.fromAvgJson(Map<String, dynamic> json) {
    return AgrosmartMetric(
      temperature: (json['temperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      soilMoisture: (json['soil_moisture'] as num).toDouble(),
      time: json['_time'].toString(),
    );
  }
}
