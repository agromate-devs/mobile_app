import 'package:flutter/material.dart';

import 'plant_details.dart';

// Represents a color with its name for search page
class ColorName {
  final String name;
  final Color value;

  ColorName(this.name, this.value);
}

// Represents a plant with its details and care settings for UI display and interaction
// It's a middle layer between the raw PlantDetails data and the UI, providing additional properties and methods for easier handling in the app
class Plant {
  int id;
  String image;
  String imageCopyright;
  String description;
  String name;
  PlantDetails details;
  int difficultyLevel;

  // Name of the plant article in the website docs (e.g. "basil").
  // Read-only: not sent back to the server in toJson()
  String? docsArticle;

  Plant({
    required this.id,
    required this.image,
    required this.imageCopyright,
    required this.description,
    required this.name,
    required this.details,
    this.difficultyLevel = 0,
    this.docsArticle,
  });

  factory Plant.fromJson(Map<String, dynamic> json) {
    // try {
    return Plant(
      id: (json['id'] as int?) ?? 0,
      image: json['image']?.toString() ?? '',
      imageCopyright: json['imageCopyright']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      details: PlantDetails.fromJson(json),
      difficultyLevel: json['difficultyLevel'] != null
          ? (json['difficultyLevel'] as int)
          : 0,
      docsArticle: json['docsArticle'] as String?,
    );
  }

  // Supported colors for plant care settings
  static List<ColorName> defaultColors = [
    ColorName("White", const Color(0xFFFFFFFF)),
    ColorName("Red", const Color(0xFFFF0000)),
    ColorName("Orange", const Color(0xFFFFA500)),
    ColorName("Yellow", const Color(0xFFFFFF00)),
    ColorName("Green", const Color(0xFF00FF00)),
    ColorName("Blue", const Color(0xFF0000FF)),
    ColorName("Purple", const Color(0xFF800080)),
    ColorName("Pink", const Color(0xFFFFC0CB)),
  ];

  static const String docsBaseUrl = 'https://agromate-devs.github.io/website/';

  // Link to the plant article in the website docs, null if the plant has none
  Uri? get docsUrl {
    if (docsArticle == null || docsArticle!.isEmpty) return null;
    return Uri.parse(docsBaseUrl).resolve('docs?article=$docsArticle');
  }

  double get temperatureMin => details.temperatureMin;

  double get temperatureMax => details.temperatureMax;

  int get humidity => details.targetHumidity;

  // Convert int ARGB32 color to ColorName
  ColorName getLightColor() {
    return defaultColors.firstWhere(
      (colorName) => colorName.value.toARGB32() == details.lightColor,
      orElse: () => ColorName("Custom", Color(details.lightColor)),
    );
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> plant = {
      'id': id,
      'image': image,
      'imageCopyright': imageCopyright,
      'description': description,
      'name': name,
      'difficultyLevel': difficultyLevel,
    };
    plant.addAll(details.toJson());
    return plant;
  }
}
