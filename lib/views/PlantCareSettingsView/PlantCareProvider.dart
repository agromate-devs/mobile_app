import 'package:agromate_mobile_app/views/PlantCareSettingsView/PlantCareSettingsModel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils.dart';

class PlantCareProvider extends GetConnect {
  Future<String> registerAgrosmart(
    String username,
    String macAddress,
    String espPassword,
    String plantID,
    PlantDetails plantDetails,
    SharedPreferencesAsync prefs,
  ) async {
    final apiUrl = dotenv.env['API_URL'];
    final jwtToken = await getToken(prefs);
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final Map<String, dynamic> body = {
      'username': username,
      'macAddress': macAddress,
      'espPassword': espPassword,
      'plantID': plantID,
    };
    body.addAll(plantDetails.toJson());

    final response = await post(
      '$apiUrl/agrosmart',
      body,
      headers: {"Authorization": "Bearer $jwtToken"},
    );

    if (!response.isOk || response.bodyString == null) {
      print(
        "Error during login: ${response.statusCode} - ${response.statusText}",
      );
      return "";
    }

    return response.body["message"] ?? "";
  }
}
