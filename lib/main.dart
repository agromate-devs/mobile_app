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
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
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
