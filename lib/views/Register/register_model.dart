import '../../utils.dart';

class RegisterModel {
  String? _username = "";
  String? _password = "";
  String? _email = "";

  /// Stores [value] only if it passes [isValidString], otherwise sets the
  /// username to `null` so that the registration request is not sent.
  void setUsername(String value) {
    _username = isValidString(value) ? value : null;
  }

  /// Stores [value] only if it passes [isValidPassword], otherwise sets the
  /// password to `null` so that the registration request is not sent.
  void setPassword(String value) {
    _password = isValidPassword(value) ? value : null;
  }

  /// Stores [value] only if it passes [isValidEmail], otherwise sets the
  /// email to `null` so that the registration request is not sent.
  void setEmail(String value) {
    _email = isValidEmail(value) ? value : null;
  }

  String? get username => _username;

  String? get password => _password;

  String? get email => _email;
}
