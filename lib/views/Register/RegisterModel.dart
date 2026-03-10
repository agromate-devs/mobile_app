import 'package:get/get.dart';

class RegisterModel extends GetxController {
  var _username = "".obs;
  var _password = "".obs;
  var _email = "".obs;

  void setUsername(String value) {
    _username.value = value;
  }

  void setPassword(String value) {
    _password.value = value;
  }

  void setEmail(String value) {
    _email.value = value;
  }

  String get username => _username.value;

  String get password => _password.value;

  String get email => _email.value;
}
