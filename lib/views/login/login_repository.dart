import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class LoginRepository {
  Future<dynamic> login(String username, String password) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final credentials = base64Encode(utf8.encode('$username:$password'));
      final response = await http.get(
        Uri.parse('$apiUrl/login'),
        headers: {'Authorization': 'Basic $credentials'},
      );

      if (response.statusCode != 200) {
        debugPrint(
          "Error during login: ${response.statusCode} - ${response.body}",
        );
        return "";
      }

      return jsonDecode(response.body);
    } catch (e) {
      debugPrint('login failed: $e');
      return "";
    }
  }
}
