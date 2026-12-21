import 'package:mobx/mobx.dart';

import '../../utils.dart';

part 'login_model.g.dart';

class LoginModel = _LoginModel with _$LoginModel;

abstract class _LoginModel with Store {
  String? _username = "";

  String? _password = "";

  /// When each username can try to log in again, from the Retry-After header
  /// of a 429 response. The server blocks per username, so the app does too.
  final Map<String, DateTime> _lockedUntil = {};

  /// Seconds left before the current username can log in again; 0 if it is
  /// not blocked.
  @observable
  int cooldownSeconds = 0;

  /// Whether some username is still blocked, so the countdown must go on.
  bool get hasActiveCooldowns => _lockedUntil.isNotEmpty;

  /// Stores [value] only if it passes [isValidString], otherwise sets the
  /// username to `null` so that the login request is not sent.
  void setUsername(String value) {
    _username = isValidString(value) ? value : null;
    refreshCooldown();
  }

  /// Stores [value] only if it passes [isValidString], otherwise sets the
  /// password to `null` so that the login request is not sent.
  void setPassword(String value) {
    _password = isValidString(value) ? value : null;
  }

  /// Blocks [username] for [seconds]; refreshes at once so the button is
  /// disabled without waiting for the timer.
  @action
  void lockUsername(String username, int seconds) {
    _lockedUntil[username] = DateTime.now().add(Duration(seconds: seconds));
    refreshCooldown();
  }

  /// Drops the expired blocks and updates [cooldownSeconds] for the current
  /// username.
  @action
  void refreshCooldown() {
    final now = DateTime.now();
    _lockedUntil.removeWhere((_, until) => !until.isAfter(now));

    final until = _username == null ? null : _lockedUntil[_username];
    cooldownSeconds = until == null
        ? 0
        // Rounded up, so the button shows "1s" and not "0s" in the last second
        : (until.difference(now).inMilliseconds / 1000).ceil();
  }

  String? get username => _username;

  String? get password => _password;
}
