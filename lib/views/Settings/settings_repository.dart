import 'dart:convert';

import 'package:agromate/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils/base_repository.dart';

class SettingsRepository extends BaseRepository {
  Future<bool> updateProfileUsername(String newUsername) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final Map<String, dynamic> body = {'username': newUsername};

      final url = Uri.parse('$apiUrl/user');
      final response = await httpClient.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $sessionToken",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint('PATCH error: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('updateProfileUsername failed: $e');
      return false;
    }
  }

  /// Returns null on success, otherwise an error message to show to the user
  Future<String?> updateProfileEmail(String newEmail) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final Map<String, dynamic> body = {'email': newEmail};

      final url = Uri.parse('$apiUrl/user');
      final response = await httpClient.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $sessionToken",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return null;
      }
      debugPrint('PATCH error: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 409) {
        return "This email is already used by another account.";
      }
      return "Failed to change email. Please try again.";
    } catch (e) {
      debugPrint('updateProfileEmail failed: $e');
      return "Failed to change email. Please try again.";
    }
  }

  Future<bool> updateProfilePassword(String password) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final Map<String, dynamic> body = {'password': password};

      final url = Uri.parse('$apiUrl/user');
      final response = await httpClient.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $sessionToken",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint('PATCH error: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('updateProfilePassword failed: $e');
      return false;
    }
  }

  Future<bool> deleteAccount(BuildContext context) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final url = Uri.parse('$apiUrl/user');
      final response = await httpClient.delete(
        url,
        headers: {
          'Content-Type': 'text/plain',
          "Authorization": "Bearer $sessionToken",
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint('PATCH error: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('deleteAccount failed: $e');
      return false;
    }
  }
}
