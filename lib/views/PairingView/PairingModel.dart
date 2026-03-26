import 'package:get/get.dart';

class PairingModel {
  RxString _password = "".obs;

  void setPassword(String value) {
    _password.value = value;
  }

  String get password => _password.value;
}
