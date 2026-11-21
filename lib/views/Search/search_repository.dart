import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../models/Plant.dart';
import '../../utils.dart';
import '../../utils/base_repository.dart';

class SearchRepository extends BaseRepository {
  Future<List<Plant>?> getPlants() async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final response = await httpClient.get(
        Uri.parse('$apiUrl/plants'),
        headers: {"Authorization": "Bearer $sessionToken"},
      );

      if (response.statusCode != 200) {
        debugPrint("Network error: ${response.statusCode} - ${response.body}");
        return null;
      }
      final body = jsonDecode(response.body);
      return (body["data"] as List).map((e) => Plant.fromJson(e)).toList();
    } catch (e) {
      debugPrint('getPlants failed: $e');
      return null;
    }
  }

  Future<bool> deletePlant(int plantId) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final response = await httpClient.delete(
        Uri.parse('$apiUrl/plant?id=$plantId'),
        headers: {"Authorization": "Bearer $sessionToken"},
      );

      if (response.statusCode != 200) {
        debugPrint(
          "Failed to delete plant: ${response.statusCode} - ${response.body}",
        );
        return false;
      }
      return true;
    } catch (e) {
      debugPrint('deletePlant failed: $e');
      return false;
    }
  }
}
