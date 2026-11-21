import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../models/plant_details.dart';
import '../../utils.dart';
import '../../utils/base_repository.dart';

class PlantCareRepository extends BaseRepository {
  Future<bool> registerAgrosmart(
    String macAddress,
    String espPassword,
    String plantID,
    PlantDetails plantDetails,
  ) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final Map<String, dynamic> body = {
        'macAddress': macAddress,
        'espPassword': espPassword,
        'plantID': plantID,
      };
      body.addAll(plantDetails.toJson());

      final response = await httpClient.post(
        Uri.parse('$apiUrl/agrosmart'),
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
      debugPrint('registerAgrosmart failed: $e');
      return false;
    }
  }

  Future<bool> updateAgrosmart(
    String macAddress,
    PlantDetails plantDetails,
  ) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final Map<String, dynamic> body = {'macAddress': macAddress};
      body.addAll(plantDetails.toJson());

      final url = Uri.parse('$apiUrl/agrosmart');
      final response = await httpClient.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $sessionToken",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint('PATCH error: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('updateAgrosmart failed: $e');
      return false;
    }
  }
}
