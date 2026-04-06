import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils.dart';

class HomePageProvider extends GetConnect {
  Future<dynamic> getAgrosmarts(SharedPreferencesAsync prefs) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final jwtToken = await getToken(prefs);

    final response = await get(
      '$apiUrl/agrosmart',
      headers: {"Authorization": "Bearer $jwtToken"},
    );

    if (!response.isOk || response.bodyString == null) {
      print(
        "Error during login: ${response.statusCode} - ${response.statusText}",
      );
      return "";
    }

    // debugPrint("Response body: ${response.body}");
    // debugPrint("Response body data: ${response.body["data"]}");

    return response.body["data"] ?? "";
  }

  Future<dynamic> getAgrosmarMetrics(
      String agrosmarId, SharedPreferencesAsync prefs) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final jwtToken = await getToken(prefs);

    final response = await get(
      '$apiUrl/agrosmart_metrics?id=$agrosmarId&limit=1',
      headers: {"Authorization": "Bearer $jwtToken"},
    );

    if (!response.isOk || response.bodyString == null) {
      print(
        "Error fetching metrics: ${response.statusCode} - ${response.statusText}",
      );
      return null;
    }

    return response.body["data"] ?? null;
  }
}
