import 'dart:io';

import 'package:agromate/models/app_caches.dart';
import 'package:agromate/utils/firebase/local_notifications_utils.dart';
import 'package:agromate/views/MainUI/main_ui.dart';
import 'package:agromate/views/login/login_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'firebase_options.dart';
import 'utils/login_utils.dart';
import 'models/profile_image/profile_image.dart';
import 'models/user_permissions/user_permissions.dart';
import 'views/Wishlist/wishlist_model.dart';

void main() async {
  await dotenv.load();
  GetIt.instance.registerSingleton<FlutterSecureStorage>(
    const FlutterSecureStorage(),
  );
  // Models shared between pages
  GetIt.instance.registerSingleton<WishlistChangeNotifier>(
    WishlistChangeNotifier(),
  );
  GetIt.instance.registerSingleton<ProfileImage>(ProfileImage());
  GetIt.instance.registerSingleton<UserPermissions>(UserPermissions());
  registerAppCaches();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (!kIsWeb) {
    if (Platform.isIOS) {
      FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
    if (Platform.isAndroid) await setupForegroundNotifications();
  }
  runApp(
    MaterialApp(
      navigatorKey: navigatorKey,
      home: MainApp(),
      theme: ThemeData(
        primaryColor: const Color(0xFF5CBB9A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2ECC71),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            foregroundColor: Colors.white,
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            elevation: 2,
          ),
        ),
      ),
    ),
  );
}

class MainApp extends StatelessWidget {
  final secureStorage = GetIt.instance<FlutterSecureStorage>();

  MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: secureStorage.read(key: "authToken"),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          body: snapshot.data != null ? const MainUI() : LoginView(),
        );
      },
    );
  }
}
