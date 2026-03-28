import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';

import '../../utils.dart';

class RegisterProvider extends GetConnect {
  Future<String> register(
    String email,
    String username,
    String password,
  ) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final response = await post('$apiUrl/register', {
      'email': email,
      'username': username,
      'password': hashPassword(password),
    });

    if (!response.isOk || response.bodyString == null) {
      return "";
    }

    return response.bodyString!;
  }
}
