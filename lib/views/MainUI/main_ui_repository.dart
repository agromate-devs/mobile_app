import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils/base_repository.dart';

class MainUIRepository extends BaseRepository {
  static const Duration _healthTimeout = Duration(seconds: 10);

  /// Returns true when the server answers the /health endpoint with a 2xx
  Future<bool> checkServerHealth() async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception('API_URL is not defined in .env file');
    }

    try {
      final response = await httpClient
          .get(Uri.parse('$apiUrl/health'))
          .timeout(_healthTimeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('Server health check failed: $e');
      return false;
    }
  }
}
