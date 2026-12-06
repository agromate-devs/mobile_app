import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../../models/user.dart';
import '../../models/role.dart';
import '../../models/user_permissions/user_permissions.dart';
import '../../utils.dart';
import '../../utils/authenticated_http_client.dart';
import '../../utils/base_repository.dart';

/// Result of an administration request. [message] is the error sent by the
/// server (e.g. "Protected role"), shown to the user on failure.
class AdminResponse<T> {
  final int statusCode;
  final String? message;
  final T? data;

  const AdminResponse(this.statusCode, {this.message, this.data});

  // Network error or unexpected body
  const AdminResponse.failed() : this(0);

  bool get success => statusCode == 200;

  // Already handled by AuthenticatedHttpClient with an alert and a refresh
  // of the permissions, which hides the administration section
  bool get forbidden => statusCode == 403;
}

/// Administration endpoints: they need the admin role, checked by the server.
class AdminRepository extends BaseRepository {
  // A 403 here means that the user isn't an admin anymore
  @override
  final httpClient = AuthenticatedHttpClient(
    forbiddenMessage: "Only admins can manage roles and permissions",
  );

  Future<AdminResponse<List<Role>>> getRoles() async {
    final response = await _send('GET', '/role');
    if (!response.success) {
      return AdminResponse(response.statusCode, message: response.message);
    }
    final roles = response.data!['data']['roles'] as List<dynamic>;
    return AdminResponse(
      200,
      data: roles.map((json) => Role.fromJson(json)).toList(),
    );
  }

  Future<AdminResponse<List<User>>> getUsers() async {
    final response = await _send('GET', '/users');
    if (!response.success) {
      return AdminResponse(response.statusCode, message: response.message);
    }
    final users = response.data!['data']['users'] as List<dynamic>;
    return AdminResponse(
      200,
      data: users.map((json) => User.fromJson(json)).toList(),
    );
  }

  Future<AdminResponse<void>> createRole(
    String name,
    String? description,
    Set<Permission> permissions,
  ) => _send('POST', '/role', {
    'name': name,
    'description': ?description,
    'permissions': _values(permissions),
  });

  /// [description] replaces the current one (null removes it), [newName] and
  /// [permissions] are changed only if given: the permissions replace the
  /// current ones.
  Future<AdminResponse<void>> editRole(
    String name, {
    String? newName,
    String? description,
    Set<Permission>? permissions,
  }) => _send('PATCH', '/role', {
    'name': name,
    'newName': ?newName,
    'description': description,
    if (permissions != null) 'permissions': _values(permissions),
  });

  Future<AdminResponse<void>> deleteRole(String name) =>
      _send('DELETE', '/role', {'name': name});

  /// [roles] replace the current roles of the user.
  Future<AdminResponse<void>> setUserRoles(
    String username,
    List<String> roles,
  ) => _send('PUT', '/user_role', {'username': username, 'roles': roles});

  Future<AdminResponse<void>> grantPermission(
    String username,
    Permission permission,
  ) => _send('PATCH', '/permission', {
    'username': username,
    'permissions': [permission.value],
  });

  Future<AdminResponse<void>> revokePermission(
    String username,
    Permission permission,
  ) => _send('DELETE', '/permission', {
    'username': username,
    'permissions': [permission.value],
  });

  static List<String> _values(Set<Permission> permissions) =>
      permissions.map((permission) => permission.value).toList();

  // Sends the request and decodes the body, which on success is in data
  Future<AdminResponse<Map<String, dynamic>>> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final apiUrl = dotenv.env['API_URL'];
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final request = http.Request(method, Uri.parse('$apiUrl$path'));
      request.headers['Authorization'] = 'Bearer ${getToken()}';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final response = await http.Response.fromStream(
        await httpClient.send(request),
      );

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode != 200) {
        debugPrint(
          'Admin request $method $path failed: ${response.statusCode} - ${response.body}',
        );
      }
      return AdminResponse(
        response.statusCode,
        message: decoded['message'] as String?,
        data: decoded,
      );
    } catch (e) {
      debugPrint('Admin request $method $path failed: $e');
      return const AdminResponse.failed();
    }
  }
}
