import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils.dart';
import '../../utils/base_repository.dart';
import 'user_permissions.dart';

class UserPermissionsRepository extends BaseRepository {
  static const path = '/user/permissions';

  /// Permission and role names of the logged user, or null if the request
  /// failed.
  Future<({List<dynamic> permissions, List<dynamic> roles})?>
  getPermissions() async {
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
      // do everything, so all the permissions are granted (there are no roles)
      if (response.statusCode == 404) {
        return (
          permissions: [
            for (final permission in Permission.values) permission.value,
          ],
          roles: <dynamic>[],
        );
      }
      if (response.statusCode != 200) {
        debugPrint(
          'Error fetching permissions: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
      final data = jsonDecode(response.body)['data'];
      return (
        permissions: data['permissions'] as List<dynamic>,
        // Missing on servers before the administration section
        roles: (data['roles'] as List<dynamic>?) ?? <dynamic>[],
      );
    } catch (e) {
      debugPrint('getPermissions failed: $e');
      return null;
    }
  }
}
