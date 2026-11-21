import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../models/Plant.dart';
import '../../utils.dart';
import '../../utils/base_repository.dart';

class WishListRepository extends BaseRepository {
  Future<List<Plant>?> getPlants() async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final response = await httpClient.get(
        Uri.parse('$apiUrl/wishlist'),
        headers: {"Authorization": "Bearer $sessionToken"},
      );

      if (response.statusCode != 200) {
        debugPrint("Network error: ${response.statusCode} - ${response.body}");
        return null;
      }
      final body = jsonDecode(response.body);

      return (json.decode(body["message"]) as List)
          .map((e) => Plant.fromJson(e["plant"]))
          .toList();
    } catch (e) {
      debugPrint('getPlants failed: $e');
      return null;
    }
  }

  Future<bool> removePlant(int plantId) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final response = await httpClient.delete(
        Uri.parse('$apiUrl/wishlist?plantId=$plantId'),
        headers: {
          "Authorization": "Bearer $sessionToken",
          "contentType": "text/plain",
        },
      );

      if (response.statusCode != 200) {
        debugPrint("Network error: ${response.statusCode} - ${response.body}");
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('removePlant failed: $e');
      return false;
    }
  }
}
