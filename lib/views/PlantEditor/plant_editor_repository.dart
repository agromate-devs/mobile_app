import 'dart:convert';

import 'package:agromate/models/Plant.dart';
import 'package:agromate/utils/login_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils/base_repository.dart';

class PlantEditorRepository extends BaseRepository {
  Future<bool> addNewPlant(Plant plant) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final Map<String, dynamic> body = plant.toJson();
      body.remove("id"); // Remove ID for new plant creation
      // Remove these field as it's not needed for the API
      body.remove("isTimeBasedIrrigationEnabled");
      body.remove("isTimeBasedHumidificationEnabled");
      final response = await httpClient.post(
        Uri.parse('$apiUrl/plant'),
        body: jsonEncode(body),
        headers: {
          "Authorization": "Bearer $sessionToken",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode != 200) {
        debugPrint(
          "Error during login: ${response.statusCode} - ${response.body}",
        );
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('addNewPlant failed: $e');
      return false;
    }
  }

  Future<bool> updatePlant(Plant plant) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final Map<String, dynamic> body = plant.toJson();
      // Remove these field as it's not needed for the API
      body.remove("isTimeBasedIrrigationEnabled");
      body.remove("isTimeBasedHumidificationEnabled");
      final response = await httpClient.put(
        Uri.parse('$apiUrl/plant'),
        body: jsonEncode(body),
        headers: {
          "Authorization": "Bearer $sessionToken",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode != 200) {
        debugPrint(
          "Error during login: ${response.statusCode} - ${response.body}",
        );
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('updatePlant failed: $e');
      return false;
    }
  }
}
