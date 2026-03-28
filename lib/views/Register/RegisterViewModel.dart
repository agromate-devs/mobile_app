import 'package:get/get.dart';

import '../../utils.dart';
import 'RegisterModel.dart';
import 'RegisterProvider.dart';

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
