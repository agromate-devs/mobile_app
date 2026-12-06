import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils.dart';
import '../../utils/base_repository.dart';

class UserPermissionsRepository extends BaseRepository {
  static const path = '/user/permissions';

  /// Permission names of the logged user, or null if the request failed.
  Future<List<dynamic>?> getPermissions() async {
    final apiUrl = dotenv.env['API_URL'];
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final response = await httpClient.get(
        Uri.parse('$apiUrl$path'),
        headers: {"Authorization": "Bearer ${getToken()}"},
      );
      if (response.statusCode != 200) {
        debugPrint(
          'Error fetching permissions: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
      return jsonDecode(response.body)['data']['permissions'] as List<dynamic>;
    } catch (e) {
      debugPrint('getPermissions failed: $e');
      return null;
    }
  }
}
