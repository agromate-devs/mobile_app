import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class ForgotPasswordRepository {
  Future<bool> sendResetRequest(String email) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    try {
      final response = await http.get(
        Uri.parse('$apiUrl/forgot_password?email=$email'),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('sendResetRequest failed: $e');
      return false;
    }
  }
}
