import 'package:flutter/material.dart';

enum LightColor { WHITE, RED, GREEN, BLUE, YELLOW, ORANGE, PURPLE, MAGENTA }

class Plant {
  int id;
  String image;
  String imageCopyright;
  String description;
  String name;
  double temperatureMin;
  double temperatureMax;
  int humidity;
  LightColor? lightColor;
  Color plantColor;
  int? lightIntensity;
  int? lightDuration;
  int? wateringFrequency;
  bool? wateringIfDry;
  int? drynessThreshold;
  bool? wateringAtLight;
  int? wateringDuration;
  int difficultyLevel;

  Plant({
    required this.id,
    required this.image,
    required this.imageCopyright,
    required this.description,
    required this.name,
    required this.temperatureMin,
    required this.temperatureMax,
    required this.humidity,
    required this.lightColor,
    required this.plantColor,
    this.lightIntensity,
    this.lightDuration,
    this.wateringFrequency,
    this.wateringIfDry,
    this.drynessThreshold,
    this.wateringAtLight,
    this.wateringDuration = 10,
    this.difficultyLevel = 0,
  });

  factory Plant.fromJson(Map<String, dynamic> json) {
    Color plantColor = const Color(0xFF2ECC71); // Fallback color(green)
    if (json['plantColor'] != null && json['plantColor'].isNotEmpty) {
      try {
        String hexColor = json['plantColor'].toString().replaceFirst('#', '');
        if (hexColor.length == 6) {
          hexColor = 'ff$hexColor';
        }
        plantColor = Color(int.parse(hexColor, radix: 16));
      } catch (e) {
        debugPrint('Error during color conversion: $e');
      }
    }

    try {
      return Plant(
        id: json['id'],
        image: json['image'],
        imageCopyright: json['imageCopyright'],
        description: json['description'],
        name: json['name'],
        temperatureMin: (json['temperatureMin'] as int).toDouble(),
        temperatureMax: (json['temperatureMax'] as int).toDouble(),
        humidity: (json['humidity'] as int),
        lightColor: json['lightColor'] != null
            ? LightColor.values.byName(
                json['lightColor'].toString().toUpperCase(),
              )
            : LightColor.WHITE,
        plantColor: plantColor,
        lightIntensity: (json['lightIntensity'] as int?),
        lightDuration: json['lightDuration'],
        wateringFrequency: json['wateringFrequency'],
        wateringIfDry: json['wateringIfDry'],
        drynessThreshold: (json['drynessThreshold'] as int?),
        wateringAtLight: json['wateringAtLight'],
        // wateringDuration: json['wateringDuration'],
        difficultyLevel: json['difficultyLevel'] != null
            ? (json['difficultyLevel'] as int)
            : 0,
      );
    } catch (e) {
      throw Exception('Error during JSON parsing: $e');
    }
  }

  Color getLightColor() {
    switch (lightColor) {
      case LightColor.RED:
        return Colors.red;
      case LightColor.GREEN:
        return Colors.green;
      case LightColor.BLUE:
        return Colors.blue;
      case LightColor.YELLOW:
        return Colors.yellow;
      case LightColor.ORANGE:
        return Colors.orange;
      case LightColor.PURPLE:
        return Colors.purple;
      case LightColor.MAGENTA:
        return Colors.pink;
      case LightColor.WHITE:
      default:
        return Colors.white;
    }
  }
}
