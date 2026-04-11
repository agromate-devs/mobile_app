import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils.dart';

class AgrosmartDetailProvider extends GetConnect {
  Future<List<dynamic>?> getAgrosmartMetrics(
    String agrosmartId,
    SharedPreferencesAsync prefs,
  ) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    final jwtToken = await getToken(prefs);
    final response = await get(
      '$apiUrl/agrosmart_mean_metrics?id=$agrosmartId&interval=24&time_window=7',
      headers: {'Authorization': 'Bearer $jwtToken'},
    );

    if (!response.isOk || response.bodyString == null) {
      print(
        'Error fetching metrics: ${response.statusCode} - ${response.statusText}',
      );
      return null;
    }

    final data = response.body['data'];
    if (data is List<dynamic>) {
      return data;
    }

    return null;
  }

  Future<bool> deleteAgrosmart(
    String agrosmartId,
    SharedPreferencesAsync prefs,
  ) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    final jwtToken = await getToken(prefs);
    final response = await delete(
      '$apiUrl/agrosmart',
      headers: {'Authorization': 'Bearer $jwtToken'},
      contentType: "text/plain", // Avoid fastify error due to empty body
      query: {"id": agrosmartId},
    );

    if (!response.isOk || response.bodyString == null) {
      print(
        'Error fetching metrics: ${response.statusCode} - ${response.statusText}',
      );
      return false;
    }
    return true;
  }

  Future<bool> startHydration(
    String macAddress,
    int hydrationDuration,
    SharedPreferencesAsync prefs,
  ) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    final jwtToken = await getToken(prefs);
    final response = await post(
      '$apiUrl/agrosmart_control',
      headers: {'Authorization': 'Bearer $jwtToken'},
      {"macAddress": macAddress, "hydrate": hydrationDuration, "humidify": 0},
    );

    if (!response.isOk || response.bodyString == null) {
      print(
        'Error fetching metrics: ${response.statusCode} - ${response.statusText}',
      );
      return false;
    }

    return true;
  }

  Future<bool> startHumidification(
    String macAddress,
    int humidificationDuration,
    SharedPreferencesAsync prefs,
  ) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    final jwtToken = await getToken(prefs);
    final response = await post(
      '$apiUrl/agrosmart_control',
      headers: {'Authorization': 'Bearer $jwtToken'},
      {
        "macAddress": macAddress,
        "hydrate": 0,
        "humidify": humidificationDuration,
      },
    );

    if (!response.isOk || response.bodyString == null) {
      print(
        'Error fetching metrics: ${response.statusCode} - ${response.statusText}',
      );
      return false;
    }

    return true;
  }
}
