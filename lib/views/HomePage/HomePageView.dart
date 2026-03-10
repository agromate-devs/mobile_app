import 'package:agromate_mobile_app/utils.dart';
import 'package:agromate_mobile_app/views/HomePage/HomePageViewModel.dart';
import 'package:agromate_mobile_app/widgets/AgromateAppBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

//import 'MainUIViewModel.dart';

class HomePageView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    HomePageViewModel homePageViewModel = HomePageViewModel();
    final SharedPreferencesAsync prefs = Get.find();

    return FutureBuilder(
      future: prefs.getString("authToken"),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        homePageViewModel.setJWT(parseJwt(snapshot.data!));

        return Scaffold(
          body: Column(
            children: [
              AgromateAppBar(
                title: "Hello ${homePageViewModel.username}",
                subTitle: "Welcome to Agromate!",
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
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "You don't have any plants yet.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        "Please search for plants to add to your collection.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                          fontWeight: FontWeight.w700,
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
