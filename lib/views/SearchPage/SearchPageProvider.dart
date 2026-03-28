import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/Plant.dart';

class SearchPageProvider extends GetConnect {
  final SharedPreferencesAsync prefs;

  SearchPageProvider({required this.prefs});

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
      '$apiUrl/plants',
      headers: {"Authorization": "Bearer $jwtToken"},
    );
    print("Response status: ${response.statusCode}");
    if (!response.isOk || response.bodyString == null) {
      print("Network error: ${response.statusCode} - ${response.statusText}");
      return null;
    }
    final body = jsonDecode(response.bodyString!);
    print("Response body: $body");
    return (body["data"] as List).map((e) => Plant.fromJson(e)).toList();
  }
}
