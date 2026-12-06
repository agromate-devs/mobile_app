import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils.dart';
import '../../utils/base_repository.dart';
import 'user_permissions.dart';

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
      // Server older than RBAC: the route doesn't exist and every user can
      // do everything, so all the permissions are granted
      if (response.statusCode == 404) {
        return [for (final permission in Permission.values) permission.value];
      }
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
