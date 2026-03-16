import 'package:agromate_mobile_app/utils.dart';
import 'package:agromate_mobile_app/views/ProfilePage/ProfilePageViewModel.dart';
import 'package:agromate_mobile_app/widgets/AgromateAppBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePageView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final SharedPreferencesAsync prefs = Get.find();
    ProfilePageViewModel profilePageViewModel = ProfilePageViewModel(prefs);

    return FutureBuilder(
      future: checkLogin(prefs),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          body: Column(
            children: [
              AgromateAppBar(
                title: "Welcome to your profile!",
                subTitle: "This is your personal dashboard",
                children: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage(
                      'assets/images/empty_profile_image.png',
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          await profilePageViewModel.logout();
                        },
                        style: ButtonStyle(
                          foregroundColor: MaterialStateProperty.all<Color>(
                            Colors.red,
                          ),
                          overlayColor: WidgetStateProperty.resolveWith<Color?>(
                            (Set<WidgetState> states) {
                              if (states.contains(WidgetState.hovered)) {
                                return Colors.red.withValues(alpha: 0.04);
                              }
                              if (states.contains(WidgetState.focused) ||
                                  states.contains(WidgetState.pressed)) {
                                return Colors.red.withValues(alpha: 0.12);
                              }
                              return null; // Defer to the widget's default.
                            },
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [Icon(Icons.add), Text("Logout")],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
