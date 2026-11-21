import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class RegisterRepository {
  Future<String> register(
    String email,
    String username,
    String password,
  ) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final response = await http.post(
        Uri.parse('$apiUrl/register'),
        body: {'email': email, 'username': username, 'password': password},
      );

      if (response.statusCode != 200) {
        return "";
      }

      return response.body;
    } catch (e) {
      debugPrint('register failed: $e');
      return "";
    }
  }
}
