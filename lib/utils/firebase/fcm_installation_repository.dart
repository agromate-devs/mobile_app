import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../login_utils.dart';
import '../base_repository.dart';

class FcmInstallationRepository extends BaseRepository {
  Future<bool> registerFid(String fid) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final url = Uri.parse('$apiUrl/fcm_installation');
      final response = await httpClient.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $sessionToken",
        },
        body: jsonEncode({'fid': fid}),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint('POST error: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('registerFid failed: $e');
      return false;
    }
  }

  // Uses a plain client instead of httpClient: this runs during logout, also
  // when it's triggered by a 401, so a 401 here must not start another logout
  Future<bool> deleteFid(String fid) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final url = Uri.parse(
        '$apiUrl/fcm_installation',
      ).replace(queryParameters: {'fid': fid});
      final response = await http
          .delete(url, headers: {"Authorization": "Bearer $sessionToken"})
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint('DELETE error: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('deleteFid failed: $e');
      return false;
    }
  }
}
