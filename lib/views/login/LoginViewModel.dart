import 'package:agromate_mobile_app/main.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils.dart';
import 'LoginModel.dart';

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

class LoginViewModel extends GetxController {
  var loginModel = LoginModel();
  var loginProvider = LoginProvider();

  final SharedPreferencesAsync prefs = Get.find();

  Future<void> login() async {
    if (isValidString(loginModel.username) != null ||
        isValidString(loginModel.password) != null) {
      return;
    }

    final token = await loginProvider.login(
      loginModel.username,
      loginModel.password,
    );
    if (token == "") {
      showMessageDialog(
        "Login failed",
        "Failed to login with provided credentials. Please try again.",
      );
      return;
    }

    await prefs.setString("authToken", token);
    Get.offAll(() => MainApp());
  }

  void setUsername(String value) {
    loginModel.setUsername(value);
  }

  void setPassword(String value) {
    loginModel.setPassword(value);
  }
}
