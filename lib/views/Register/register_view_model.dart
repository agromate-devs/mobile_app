import 'package:flutter/material.dart';

import '../../utils.dart';
import 'register_model.dart';
import 'register_repository.dart';

class RegisterViewModel {
  var registerModel = RegisterModel();
  var registerRepository = RegisterRepository();

  Future<void> register(BuildContext context) async {
    if (registerModel.username == null ||
        registerModel.password == null ||
        registerModel.email == null) {
      return;
    }

    final token = await registerRepository.register(
      registerModel.email!,
      registerModel.username!,
      registerModel.password!,
    );

    if (!context.mounted) return;

    if (token == "") {
      await showAlert(
        context,
        title: "Register failed",
        message: "Failed to Register. Please try again.",
      );
      return;
    }

    await showAlert(
      context,
      title: "Registration completed",
      message: "Your account has been created. You can now log in.",
    );
    if (!context.mounted) return;

    Navigator.of(context).pop();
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
