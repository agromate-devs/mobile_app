import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../main.dart';
import '../../utils.dart';
import 'login_model.dart';
import 'login_repository.dart';

class LoginViewModel {
  var loginModel = LoginModel();
  var loginRepository = LoginRepository();

  final FlutterSecureStorage secureStorage =
      GetIt.instance<FlutterSecureStorage>();

  String get username => loginModel.username ?? '';

  Future<void> login(BuildContext context) async {
    String? username = loginModel.username;
    String? password = loginModel.password;

    if (username == null || password == null) {
      return;
    }

    if(username.isEmpty || password.isEmpty) {
      return;
    }

    dynamic loginResponse;
    try {
      loginResponse = await loginRepository.login(
        username,
        password,
      );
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

  void setUsername(String value) {
    loginModel.setUsername(value);
  }

  void setPassword(String value) {
    loginModel.setPassword(value);
  }

  bool get isPasswordVisible => loginModel.isPasswordVisible;

  bool get hasPasswordInput => loginModel.hasPasswordInput;

  void togglePasswordVisibility() {
    loginModel.togglePasswordVisibility();
  }
}
