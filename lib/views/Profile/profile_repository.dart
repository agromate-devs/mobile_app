import 'dart:convert';

import 'package:agromate/models/user_profile.dart';
import 'package:agromate/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../utils/base_repository.dart';

class ProfileRepository extends BaseRepository {
  Future<bool> updateProfileImage(String encodedImage) async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final Map<String, dynamic> body = {'profileImage': encodedImage};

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
      debugPrint('updateProfileImage failed: $e');
      return false;
    }
  }

  Future<UserProfile?> refreshProfile() async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final url = Uri.parse('$apiUrl/user');
      final response = await httpClient.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $sessionToken",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(jsonDecode(response.body)["message"]);
        return UserProfile.fromJson(data);
      } else {
        debugPrint('GET error: ${response.statusCode} - ${response.body}');
      }
      return null;
    } catch (e) {
      debugPrint('refreshProfile failed: $e');
      return null;
    }
  }

  /// Returns false if the server didn't invalidate the session
  Future<bool> logout() async {
    final apiUrl = dotenv.env['API_URL'];
    final sessionToken = getToken();
    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final url = Uri.parse('$apiUrl/logout');
      final response = await httpClient.delete(
        url,
        headers: {"Authorization": "Bearer $sessionToken"},
      );

      if (response.statusCode != 200) {
        debugPrint('DELETE error: ${response.statusCode} - ${response.body}');
        return false;
      }
      return true;
    } catch (e) {
      debugPrint('logout failed: $e');
      return false;
    }
  }
}
