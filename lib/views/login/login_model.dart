import 'package:mobx/mobx.dart';

import '../../utils.dart';

part 'login_model.g.dart';

class LoginModel = _LoginModel with _$LoginModel;

abstract class _LoginModel with Store {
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
