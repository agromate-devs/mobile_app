import 'package:get/get.dart';

class LoginModel extends GetxController {
  var _username = "".obs;
  var _password = "".obs;

  void setUsername(String value) {
    _username.value = value;
  }

  void setPassword(String value) {
    _password.value = value;
  }

  String get username => _username.value;

  String get password => _password.value;
}
