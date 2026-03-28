import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/Plant.dart';

class WishListProvider extends GetConnect {
  final SharedPreferencesAsync prefs;

  WishListProvider({required this.prefs});

  Future<List<Plant>?> getPlants() async {
    final apiUrl = dotenv.env['API_URL'];
    final jwtToken = await prefs.getString("authToken");

    if (jwtToken == null) {
      throw Exception("JWT token is not found in SharedPreferences");
    }

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final response = await get(
      '$apiUrl/wishlist',
      headers: {"Authorization": "Bearer $jwtToken"},
    );

    if (!response.isOk || response.bodyString == null) {
      print("Network error: ${response.statusCode} - ${response.statusText}");
      return null;
    }
    final body = jsonDecode(response.bodyString!);

    return (json.decode(body["message"]) as List)
        .map((e) => Plant.fromJson(e["plant"]))
        .toList();
  }

  Future<bool> removePlant(int plantId) async {
    final apiUrl = dotenv.env['API_URL'];
    final jwtToken = await prefs.getString("authToken");

    if (jwtToken == null) {
      throw Exception("JWT token is not found in SharedPreferences");
    }

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final response = await delete(
      '$apiUrl/wishlist',
      headers: {"Authorization": "Bearer $jwtToken"},
      contentType: "text/plain", // Avoid fastify error due to empty body
      query: {"plantId": plantId.toString()},
    );

    if (!response.isOk || response.bodyString == null) {
      print("Network error: ${response.statusCode} - ${response.statusText}");
      return false;
    }

    return true;
  }
}
