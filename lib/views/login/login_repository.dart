import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

/// Thrown when the server refuses the login (429) after too many failed attempts.
class TooManyLoginAttemptsException implements Exception {
  /// Seconds to wait before trying again, from the Retry-After header; null if missing
  final int? retryAfterSeconds;

  TooManyLoginAttemptsException(this.retryAfterSeconds);
}

class LoginRepository {
  Future<dynamic> login(String username, String password) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final http.Response response;
    try {
      final credentials = base64Encode(utf8.encode('$username:$password'));
      response = await http.get(
        Uri.parse('$apiUrl/login'),
        headers: {'Authorization': 'Basic $credentials'},
      );
    } catch (e) {
      debugPrint('login failed: $e');
      return "";
    }

    if (response.statusCode == 429) {
      throw TooManyLoginAttemptsException(
        int.tryParse(response.headers['retry-after'] ?? ''),
      );
    }

    if (response.statusCode != 200) {
      debugPrint(
        "Error during login: ${response.statusCode} - ${response.body}",
      );
      return "";
    }

    try {
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint('login failed: $e');
      return "";
    }
  }
}
