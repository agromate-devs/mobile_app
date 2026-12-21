import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../main.dart';
import '../../utils.dart';
import '../ForgotPassword/forgot_password_view.dart';
import '../Register/register_view.dart';
import 'login_model.dart';
import 'login_repository.dart';

class LoginViewModel {
  var loginModel = LoginModel();
  var loginRepository = LoginRepository();

  final FlutterSecureStorage secureStorage =
      GetIt.instance<FlutterSecureStorage>();

  /// Ticks every second, while the login page is visible, from the first 429
  /// until a successful login, to update the countdown on the login button.
  Timer? _cooldownTimer;

  String get username => loginModel.username ?? '';

  Future<void> login(BuildContext context) async {
    String? username = loginModel.username;
    String? password = loginModel.password;

    if (username == null || password == null) {
      return;
    }

    if (username.isEmpty || password.isEmpty) {
      return;
    }

    dynamic loginResponse;
    try {
      loginResponse = await loginRepository.login(username, password);
    } on TooManyLoginAttemptsException catch (ex) {
      _startCooldown(username, ex.retryAfterSeconds);
      if (!context.mounted) return;

      await showAlert(
        context,
        title: "Too many attempts",
        message:
            "Too many failed logins for this account. "
            "Please try again ${_formatRetryAfter(ex.retryAfterSeconds)}.",
      );
      return;
    } catch (ex) {
      if (!context.mounted) return;

      await showAlert(
        context,
        title: "Login failed",
        message:
            "There was an error during the request. Please try again later.",
      );
      return;
    }

    if (!context.mounted) return;

    if (loginResponse == "") {
      await showAlert(
        context,
        title: "Login failed",
        message: "Failed to login with provided credentials. Please try again.",
      );
      return;
    }

    // Logged in: the login page is left, so the countdown is not needed anymore
    _stopCooldownTimer();

    final parsedPayload = jsonDecode(loginResponse["message"]);
    final tokenValue = parsedPayload["token"];
    final tokenExpire = parsedPayload["tokenExpire"];

    final jwtValue = parsedPayload["jwt"];
    final profileImage = parsedPayload["profileImage"];
    //debugPrint("Received token: $tokenValue");
    //debugPrint("Received profile image: $profileImage");

    // Save for persistence across app restarts
    await secureStorage.write(key: "authToken", value: tokenValue);
    await secureStorage.write(key: "tokenExpire", value: tokenExpire);
    await secureStorage.write(key: "jwtToken", value: jwtValue);
    await setProfileImage(profileImage);

    if (!GetIt.instance.isRegistered<String>(instanceName: "authToken")) {
      // Current session
      GetIt.instance.registerSingleton<String>(
        tokenValue,
        instanceName: "authToken",
      );
    }

    if (!GetIt.instance.isRegistered<String>(instanceName: "tokenExpire")) {
      // Current session
      GetIt.instance.registerSingleton<String>(
        tokenExpire,
        instanceName: "tokenExpire",
      );
    }

    if (!GetIt.instance.isRegistered<String>(instanceName: "jwtToken")) {
      // Current session
      GetIt.instance.registerSingleton<String>(
        jwtValue,
        instanceName: "jwtToken",
      );
    }

    // Awaited so the first page already shows only what the user can do
    await fetchUserPermissions();

    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (context) => MainApp()));
  }

  /// Blocks [username] for [seconds] and starts the countdown timer. It runs
  /// until a successful login or until another page is opened: it is the only
  /// one refreshing the cooldown and does nothing while no username is blocked.
  void _startCooldown(String username, int? seconds) {
    if (seconds == null || seconds <= 0) return;

    loginModel.lockUsername(username, seconds);
    _ensureCooldownTimer();
  }

  void _ensureCooldownTimer() {
    _cooldownTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (loginModel.hasActiveCooldowns) loginModel.refreshCooldown();
    });
  }

  /// Stops the countdown, e.g. when leaving the login page.
  void _stopCooldownTimer() {
    _cooldownTimer?.cancel();
    _cooldownTimer = null;
  }

  /// Restarts the countdown when back on the login page, if some username is
  /// still blocked. Refreshes at once, so the button doesn't show the value
  /// it had when the page was left.
  void _resumeCooldownTimer() {
    loginModel.refreshCooldown();
    if (loginModel.hasActiveCooldowns) _ensureCooldownTimer();
  }

  /// Turns the Retry-After seconds into a readable wait, e.g. "in 2 minutes"
  String _formatRetryAfter(int? seconds) {
    if (seconds == null || seconds <= 0) return "later";
    if (seconds < 60) return "in $seconds second${seconds == 1 ? '' : 's'}";

    final minutes = (seconds / 60).ceil();
    return "in $minutes minute${minutes == 1 ? '' : 's'}";
  }

  /// Opens the Forgot password page, with the username already filled in.
  Future<void> openForgotPassword(BuildContext context) {
    return _openPage(context, ForgotPasswordView(initialEmail: username));
  }

  /// Opens the Register page.
  Future<void> openRegister(BuildContext context) {
    return _openPage(context, RegisterView());
  }

  /// Opens [page] over the login page. The countdown stops while the login
  /// page is not visible and restarts when [page] is closed.
  Future<void> _openPage(BuildContext context, Widget page) async {
    _stopCooldownTimer();
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => page));
    _resumeCooldownTimer();
  }

  void setUsername(String value) {
    loginModel.setUsername(value);
  }

  void setPassword(String value) {
    loginModel.setPassword(value);
  }
}
