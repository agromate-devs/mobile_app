import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';

import '../../utils.dart';

class LoginProvider extends GetConnect {
  Future<String> login(String username, String password) async {
    final apiUrl = dotenv.env['API_URL'];

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final response = await get(
      '$apiUrl/login',
      query: {'username': username, 'password': hashPassword(password)},
    );

    if (!response.isOk || response.bodyString == null) {
      print(
        "Error during login: ${response.statusCode} - ${response.statusText}",
      );
      return "";
    }

    return response.body["message"] ?? "";
  }
}
