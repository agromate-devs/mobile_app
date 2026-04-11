import 'dart:convert';
import 'dart:math';

import 'package:agromate_mobile_app/views/login/LoginView.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

String? isValidString(String? password) {
  if (password == null || password.isEmpty) {
    return "Field cannot be empty";
  }

  return null;
}

String? checkValidEmail(String? email) {
  if (email == null || email.isEmpty) {
    return "Email cannot be empty";
  }

  return GetUtils.isEmail(email) ? null : "Please enter a valid email";
}

String? checkValidPassword(String? password) {
  if (password == null || password.isEmpty) {
    return "Password cannot be empty";
  }

  if (password.length < 8) {
    return "Password must be at least 8 characters long";
  }

  final regex = RegExp(r'^(?=.*[0-9])(?=.*[!@#\$&*~]).+$');
  if (!regex.hasMatch(password)) {
    return "Password must contain at least one number and one special character";
  }

  return null;
}

void showMessageDialog(String title, String message) {
  Get.defaultDialog(
    title: title,
    middleText: message,
    textConfirm: "OK",
    onConfirm: () => Get.back(),
  );
}

void showMessageDialogCallback(
  String title,
  String message,
  Function() callback,
) {
  Get.defaultDialog(
    title: title,
    middleText: message,
    textConfirm: "OK",
    onConfirm: callback,
  );
}

void confirmDialog(String title, String message, Function() onConfirm) {
  Get.defaultDialog(
    title: title,
    middleText: message,
    textCancel: "Cancel",
    textConfirm: "OK",
    onConfirm: onConfirm,
  );
}

Future<String?> getToken(SharedPreferencesAsync prefs) async {
  return prefs.getString("authToken");
}

Future<bool> checkLogin(SharedPreferencesAsync prefs) async {
  final token = await getToken(prefs);
  if (token == null) {
    Get.to(() => LoginView());
    return false;
  }

  int unixTimestampMs = DateTime.now().millisecondsSinceEpoch;
  final payload = parseJwt(token);
  if (payload["exp"] * 1000 < unixTimestampMs) {
    await prefs.remove("authToken");
    Get.to(() => LoginView());
    return false;
  }

  return true;
}

String hashPassword(String password) {
  final passwordBytes = utf8.encode(password);
  final passwordHash = sha512.convert(passwordBytes);
  return base64.encode(passwordHash.bytes);
}

// From: https://stackoverflow.com/questions/52017389/how-to-get-the-claims-from-a-jwt-in-my-flutter-application
Map<String, dynamic> parseJwt(String token) {
  final parts = token.split('.');
  if (parts.length != 3) {
    throw Exception('invalid token');
  }

  final payload = _decodeBase64(parts[1]);
  final payloadMap = json.decode(payload);
  if (payloadMap is! Map<String, dynamic>) {
    throw Exception('invalid payload');
  }

  return payloadMap;
}

String _decodeBase64(String str) {
  String output = str.replaceAll('-', '+').replaceAll('_', '/');

  switch (output.length % 4) {
    case 0:
      break;
    case 2:
      output += '==';
      break;
    case 3:
      output += '=';
      break;
    default:
      throw Exception('Illegal base64url string!"');
  }

  return utf8.decode(base64Url.decode(output));
}

String getUsername(String token) {
  final payload = parseJwt(token);
  return payload["username"];
}

String generateRandomPassword(int length) {
  const chars =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*()-_=+[]{}|:,.<>?';
  final rnd = Random.secure();
  return String.fromCharCodes(
    Iterable.generate(
      length,
      (_) => chars.codeUnitAt(rnd.nextInt(chars.length)),
    ),
  );
}

String formatTimestamp(String timestamp, {bool shortTimestamp = false}) {
  try {
    debugPrint("Original timestamp: ${timestamp.split('.').first}");

    final splittedTimestamp = timestamp.split("T");
    return "${splittedTimestamp[0]} ${splittedTimestamp[1].split(".").first}";
  } catch (e) {
    debugPrint("Error parsing timestamp: $e");
    return timestamp;
  }
}
