// This function assumes that the token is already stored in GetIt.
// It will throw an exception if it's not found,
// so make sure to check for its existence before calling this function.
import 'dart:convert';
import 'dart:math';

import 'package:agromate/models/app_caches.dart';
import 'package:agromate/utils.dart';
import 'package:agromate/models/profile_image/profile_image.dart';
import 'package:agromate/views/Profile/profile_repository.dart';
import 'package:agromate/views/login/login_view.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Get the auth token from store
String getToken() {
  return GetIt.instance.get(instanceName: "authToken");
}

// Get the JWT token from store
String? getJWT() {
  try {
    return GetIt.instance.get(instanceName: "jwtToken");
  } catch (e) {
    return null;
  }
}

void _returnToLogin(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => LoginView()),
    (route) => false,
  );
}

Future<bool> checkLogin(
  FlutterSecureStorage secureStorage,
  BuildContext context,
) async {
  if (!GetIt.instance.isRegistered<String>(instanceName: "authToken")) {
    debugPrint("Writing auth");
    if (await secureStorage.containsKey(key: "authToken")) {
      // If token exists in storage, load it inside session
      final token = await secureStorage.read(key: "authToken");
      GetIt.instance.registerSingleton<String>(
        token!,
        instanceName: "authToken",
      );

      final tokenExpire = await secureStorage.read(key: "tokenExpire");
      GetIt.instance.registerSingleton<String>(
        tokenExpire!,
        instanceName: "tokenExpire",
      );

      final jwtToken = await secureStorage.read(key: "jwtToken");
      GetIt.instance.registerSingleton<String>(
        jwtToken!,
        instanceName: "jwtToken",
      );

      // Awaited so the pages already show only what the user can do
      await fetchUserPermissions();
      // After the permissions, it needs userRead. Not awaited: the pages show
      // a placeholder until it's downloaded
      fetchProfileImage();
      return true;
    } else {
      if (!context.mounted) return false;
      _returnToLogin(context);
      return false;
    }
  }
  if (!GetIt.instance.isRegistered<String>(instanceName: "tokenExpire")) {
    return false;
  }

  DateTime tokenExpire = DateTime.tryParse(
    GetIt.instance.get(instanceName: "tokenExpire"),
  )!;

  int unixTimestampMs = DateTime.now().millisecondsSinceEpoch;
  if (tokenExpire.millisecondsSinceEpoch < unixTimestampMs) {
    debugPrint("Token expired, returning to login");
    if (!context.mounted) return false;
    logoutFromAccount(context, secureStorage);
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

// Get username from JWT token
String getUsername(BuildContext context) {
  String? jwt = getJWT();
  if (jwt == null) {
    _returnToLogin(context);
    return "";
  }

  final payload = parseJwt(jwt);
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

Future<void> logoutFromAccount(
  BuildContext context,
  FlutterSecureStorage secureStorage, {
  bool deleteFCM = true,
}) async {
  await secureStorage.delete(key: "jwtToken");
  await secureStorage.delete(key: "authToken");
  // Image saved by older versions of the app
  await secureStorage.delete(key: "profileImage");

  if (GetIt.instance.isRegistered<String>(instanceName: "authToken")) {
    GetIt.instance.unregister<String>(instanceName: "authToken");
  }
  if (GetIt.instance.isRegistered<String>(instanceName: "tokenExpire")) {
    GetIt.instance.unregister<String>(instanceName: "tokenExpire");
  }
  if (GetIt.instance.isRegistered<String>(instanceName: "jwtToken")) {
    GetIt.instance.unregister<String>(instanceName: "jwtToken");
  }

  // Don't remove ProfileImage singleton to avoid errors
  // in case app doesn't get restarted by the user after logout
  // (ProfileImage registered at app startup only)
  GetIt.instance<ProfileImage>().setImage("");
  clearUserPermissions();

  resetAppCaches();

  if (deleteFCM) {
    // Only true if session is expired. In other case is performed before calling logout
    await deleteFcmInstallation(sendRequest: false);
    if (context.mounted) {
      await showAlert(
        context,
        title: "Session expired",
        message: "Your session has expired. Please log in again.",
      );
    }
  }

  if (!context.mounted) return;

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => LoginView()),
    (route) => false,
  );
}

// Logout requested by the user: invalidates the session on the server,
// then clears local data and returns to the login page
Future<void> logoutUser(BuildContext context) async {
  // Remove FID in case this app is going to be used by another user
  if (await deleteFcmInstallation(sendRequest: true)) {
    if (await ProfileRepository().logout()) {
      if (!context.mounted) return;
      await logoutFromAccount(
        context,
        GetIt.instance<FlutterSecureStorage>(),
        deleteFCM: false,
      );
      return;
    }
  }

  // If the code arrive here, there was a problem in the requests
  if (!context.mounted) return;
  await showAlert(
    context,
    title: "Error",
    message: "Failed to log out. Please try again.",
  );
}
