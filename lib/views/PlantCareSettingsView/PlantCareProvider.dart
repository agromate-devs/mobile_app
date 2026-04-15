import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/PlantDetails.dart';
import '../../utils.dart';

class PlantCareProvider extends GetConnect {
  Future<String> registerAgrosmart(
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

  Future<bool> updateAgrosmart(
    String macAddress,
    PlantDetails plantDetails,
    SharedPreferencesAsync prefs,
  ) async {
    final apiUrl = dotenv.env['API_URL'];
    final jwtToken = await getToken(prefs);
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final Map<String, dynamic> body = {'macAddress': macAddress};
    body.addAll(plantDetails.toJson());

    /* final response = await patch(
      '$apiUrl/agrosmart',
      body,
      headers: {"Authorization": "Bearer $jwtToken"},
    ); */
    final url = Uri.parse('$apiUrl/agrosmart');
    final response = await http.patch(
      url,
      headers: {
        'Content-Type': 'application/json',
        "Authorization": "Bearer $jwtToken",
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      // Aggiornamento riuscito
      return true;
    } else {
      // Gestione errore
      debugPrint('PATCH error: ${response.statusCode} - ${response.body}');
      return false;
    }

    /*  if (!response.isOk || response.bodyString == null) {
      print(
        "Error during login: ${response.statusCode} - ${response.statusText}",
      );
      return "";
    }

    return response.body["message"] ?? ""; */
  }
}
