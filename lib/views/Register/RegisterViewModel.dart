import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';

import '../../utils.dart';
import 'RegisterModel.dart';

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

class RegisterViewModel extends GetxController {
  var registerModel = RegisterModel();
  var registerProvider = RegisterProvider();

  Future<void> register() async {
    if (isValidString(registerModel.username) != null ||
        (isValidString(registerModel.password) != null ||
            checkValidPassword(registerModel.password) != null) ||
        !GetUtils.isEmail(registerModel.email)) {
      return;
    }

    final token = await registerProvider.register(
      registerModel.email,
      registerModel.username,
      registerModel.password,
    );

    if (token == "") {
      showMessageDialog(
        "Register failed",
        "Failed to Register. Please try again.",
      );
      return;
    }

    Get.back();
  }

  void setEmail(String value) {
    registerModel.setEmail(value);
  }

  void setUsername(String value) {
    registerModel.setUsername(value);
  }

  void setPassword(String value) {
    registerModel.setPassword(value);
  }
}
