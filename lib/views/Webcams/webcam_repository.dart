import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils.dart';
import '../../utils/base_repository.dart';

class WebcamRepository extends BaseRepository {
  /// Returns null if the request fails
  Future<List<dynamic>?> getWebcams() async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final sessionToken = getToken();

      final response = await httpClient.get(
        Uri.parse('$apiUrl/webcam'),
        headers: {"Authorization": "Bearer $sessionToken"},
      );

      if (response.statusCode != 200) {
        debugPrint(
          "Error fetching webcams: ${response.statusCode} - ${response.body}",
        );
        return null;
      }

      final body = jsonDecode(response.body);
      if (body["success"] == true && body["message"] != null) {
        return jsonDecode(body["message"]) as List<dynamic>;
      }

      return null;
    } catch (e) {
      debugPrint('getWebcams failed: $e');
      return null;
    }
  }

  Future<bool> addWebcam(String id, String name, String password) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final sessionToken = getToken();

      final response = await httpClient.post(
        Uri.parse('$apiUrl/webcam'),
        headers: {
          "Authorization": "Bearer $sessionToken",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"id": id, "name": name, "password": password}),
      );

      if (response.statusCode != 200) {
        debugPrint(
          "Error adding webcam: ${response.statusCode} - ${response.body}",
        );
        return false;
      }

      final body = jsonDecode(response.body);
      return body["success"] == true;
    } catch (e) {
      debugPrint('addWebcam failed: $e');
      return false;
    }
  }

  Future<bool> deleteWebcam(String id) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final sessionToken = getToken();

      final response = await httpClient.delete(
        Uri.parse('$apiUrl/webcam'),
        headers: {
          "Authorization": "Bearer $sessionToken",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"id": id}),
      );

      if (response.statusCode != 200) {
        debugPrint(
          "Error deleting webcam: ${response.statusCode} - ${response.body}",
        );
        return false;
      }

      final body = jsonDecode(response.body);
      return body["success"] == true;
    } catch (e) {
      debugPrint('deleteWebcam failed: $e');
      return false;
    }
  }
}
