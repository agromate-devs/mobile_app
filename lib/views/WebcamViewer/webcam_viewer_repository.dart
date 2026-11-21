import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils.dart';
import '../../utils/base_repository.dart';

class WebcamViewerRepository extends BaseRepository {
  /// Fetches TURN credentials from the server.
  /// Returns a map with keys: username, password, ttl, urls.
  /// Returns null if the request fails.
  Future<Map<String, dynamic>?> getTurnCredentials() async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    try {
      final sessionToken = getToken();
      final response = await httpClient.get(
        Uri.parse('$apiUrl/turn'),
        headers: {'Authorization': 'Bearer $sessionToken'},
      );

      if (response.statusCode != 200) {
        debugPrint(
          'Error fetching TURN credentials: ${response.statusCode} - ${response.body}',
        );
        return null;
      }

      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic>) {
        return data;
      }

      return null;
    } catch (e) {
      debugPrint('getTurnCredentials failed: $e');
      return null;
    }
  }
}
