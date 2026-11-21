import '../../utils.dart';

class LoginModel {
  String? _username = "";
  String? _password = "";

  /// Stores [value] only if it passes [isValidString], otherwise sets the
  /// username to `null` so that the login request is not sent.
  void setUsername(String value) {
    _username = isValidString(value) ? value : null;
  }

  /// Stores [value] only if it passes [isValidString], otherwise sets the
  /// password to `null` so that the login request is not sent.
  void setPassword(String value) {
    _password = isValidString(value) ? value : null;
  }

  String? get username => _username;

  String? get password => _password;
}
