import 'package:agromate_mobile_app/utils.dart';
import 'package:agromate_mobile_app/views/MainUI/MainUI.dart';
import 'package:agromate_mobile_app/views/login/LoginView.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  await dotenv.load();

  runApp(
    GetMaterialApp(
      home: MainApp(),
      theme: ThemeData(
        primaryColor: Color(0xFF5CBB9A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF2ECC71),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            foregroundColor: Colors.white,
            // Colore del testo
            textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            elevation: 2,
          ),
        ),
      ),
    ),
  );
}

class MainApp extends StatelessWidget {
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      print("Home build");
    }

    Get.put(prefs);
    return FutureBuilder<String?>(
      future: getToken(prefs),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          //   appBar: AppBar(title: Text("Agromate")),
          body: snapshot.data != null ? MainUI() : LoginView(),
        );
      },
    );
  }
}
