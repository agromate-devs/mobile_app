import 'dart:async';

import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/utils.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:synchronized/synchronized.dart';

import 'fcm_installation_repository.dart';

final _fcmInstallationRepository = FcmInstallationRepository();

// Last Firebase Installation ID received, onRegistered may not fire again
// when register() is called on an installation that is already registered
String? _lastFid;

// Whether onRegistered is already being listened to, so that repeated calls
// (e.g. on every MainUI build) don't add duplicate listeners
bool _isListening = false;

// Active onRegistered listener, cancelled when the FID is deleted so that
// the next listenFcmRegistration (e.g. after a new login) doesn't duplicate it
StreamSubscription<String>? _onRegisteredSubscription;

// Serializes listenFcmRegistration and deleteFcmInstallation so that
// concurrent calls (e.g. multiple MainUI rebuilds while _isListening is still
// false, or multiple API calls triggering a delete) don't attach duplicate
// listeners, call register() more than once or delete the FID more than once
final _listenLock = Lock();

// Send the Firebase Installation ID (FID) to the server every time this app
// instance is registered to FCM, including when the FID changes.
// FIDs received while no user is logged in are sent at the next login.
Future<void> listenFcmRegistration(BuildContext context) {
  return _listenLock.synchronized(() async {
    // Checked inside the lock: callers that were waiting return here once
    // the first call has started listening
    if (_isListening) return;
    // Firstly check for user login
    final FlutterSecureStorage secureStorage =
        GetIt.instance<FlutterSecureStorage>();
    if (!await checkLogin(secureStorage, context)) return;

    // Web requires a VAPID key and a service worker that are not configured yet
    if (kIsWeb) return;

    try {
      final messaging = FirebaseMessaging.instance;
      // Listen before register() so the first FID is not missed
      _isListening = true;
      _onRegisteredSubscription = messaging.onRegistered.listen((fid) async {
        _lastFid = fid;
        // Without the permission the request would only get a 403
        if (!hasPermission(Permission.fcmInstallationCreate)) return;
        await _fcmInstallationRepository.registerFid(fid);
      }, onError: (e) => debugPrint("Error during FCM registration: $e"));
      await messaging.requestPermission();
      await messaging.register();
    } catch (e) {
      debugPrint("Error during FCM registration: $e");
    }
  });
}

// Remove the FID from the server so that this device stops receiving the
// notifications of the user. Must be called before the auth token is removed from GetIt.
// Return [true] in case of success(or if there isn't any FID) or [false] in case of backend error
Future<bool> deleteFcmInstallation({bool sendRequest = false}) {
  return _listenLock.synchronized(() async {
    // Checked inside the lock: callers that were waiting return here once
    // the first call has already deleted the FID
    if (!_isListening) return true;
    final fid = _lastFid;
    if (fid == null) return true;

    _isListening = false;
    await _onRegisteredSubscription?.cancel();
    _onRegisteredSubscription = null;
    if (!sendRequest) return true;
    // Without the permission the request would only get a 403: the logout
    // goes on anyway
    if (!hasPermission(Permission.fcmInstallationDelete)) return true;

    try {
      await _fcmInstallationRepository.deleteFid(fid);
      return true;
    } catch (e) {
      debugPrint("Error deleting FID: $e");
      return false;
    }
  });
}
