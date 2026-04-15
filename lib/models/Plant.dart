import 'package:flutter/material.dart';

import 'PlantDetails.dart';

class ColorName {
  final String name;
  final Color color;

  ColorName(this.name, this.color);
}

class Plant {
  int id;
  String image;
  String imageCopyright;
  String description;
  String name;
  Color plantColor;
  PlantDetails details;
  int difficultyLevel;

  Plant({
    required this.id,
    required this.image,
    required this.imageCopyright,
    required this.description,
    required this.name,
    required this.plantColor,
    required this.details,
    this.difficultyLevel = 0,
  });

  factory Plant.fromJson(Map<String, dynamic> json) {
    Color plantColor = const Color(0xFF2ECC71); // Fallback color(green)
    if (json['plantColor'] != null) {
      try {
        plantColor = Color(json['plantColor']);
      } catch (e) {
        debugPrint('Error during color conversion: $e');
      }
    }

    try {
      return Plant(
        id: (json['id'] as int?) ?? 0,
        image: json['image']?.toString() ?? '',
        imageCopyright: json['imageCopyright']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        plantColor: plantColor,
        details: PlantDetails.fromJson(json),
        difficultyLevel: json['difficultyLevel'] != null
            ? (json['difficultyLevel'] as int)
            : 0,
      );
    } catch (e) {
      throw Exception('Error during JSON parsing: $e');
    }
  }

  double get temperatureMin => details?.temperatureMin ?? 0;

  double get temperatureMax => details?.temperatureMax ?? 0;

  int get humidity => details?.humidity ?? 0;

  ColorName getLightColor() {
    if (details.lightColor == Colors.red.toARGB32()) {
      return ColorName("Red", Colors.red);
    } else if (details.lightColor == Colors.green.toARGB32()) {
      return ColorName("Green", Colors.green);
    } else if (details.lightColor == Colors.blue.toARGB32()) {
      return ColorName("Blue", Colors.blue);
    } else if (details.lightColor == Colors.yellow.toARGB32()) {
      return ColorName("Yellow", Colors.yellow);
    } else if (details.lightColor == Colors.orange.toARGB32()) {
      return ColorName("Orange", Colors.orange);
    } else if (details.lightColor == Colors.purple.toARGB32()) {
      return ColorName("Purple", Colors.purple);
    } else if (details.lightColor == Colors.pink.toARGB32()) {
      return ColorName("Pink", Colors.pink);
    } else {
      return ColorName("White", Colors.white);
    }
    // switch (lightColor) {
    //   case LightColor.RED:
    //     return Colors.red;
    //   case LightColor.GREEN:
    //     return Colors.green;
    //   case LightColor.BLUE:
    //     return Colors.blue;
    //   case LightColor.YELLOW:
    //     return Colors.yellow;
    //   case LightColor.ORANGE:
    //     return Colors.orange;
    //   case LightColor.PURPLE:
    //     return Colors.purple;
    //   case LightColor.MAGENTA:
    //     return Colors.pink;
    //   case LightColor.WHITE:
    //   default:
    //     return Colors.white;
    // }
  }
}
