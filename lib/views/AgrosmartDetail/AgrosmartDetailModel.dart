import 'package:get/get.dart';

class AgrosmartMetric {
  final double temperature;
  final double humidity;
  final String time;

  const AgrosmartMetric({
    required this.temperature,
    required this.humidity,
    required this.time,
  });

  factory AgrosmartMetric.fromJson(Map<String, dynamic> json) {
    return AgrosmartMetric(
      temperature: (json['temperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      time: json['_time'].toString(),
    );
  }

  factory AgrosmartMetric.fromAvgJson(Map<String, dynamic> json) {
    return AgrosmartMetric(
      temperature: (json['temperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      time: json['_time'].toString(),
    );
  }
}

class AgrosmartDetailModel {
  final RxList<AgrosmartMetric> metrics = <AgrosmartMetric>[].obs;

  void setMetrics(List<AgrosmartMetric> values) {
    values.sort((a, b) => b.time.compareTo(a.time));
    metrics.value = values;
  }

  AgrosmartMetric? get latestMetric {
    if (metrics.isEmpty) {
      return null;
    }

    return metrics.first;
  }
}
