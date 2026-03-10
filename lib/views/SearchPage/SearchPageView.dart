import 'package:agromate_mobile_app/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/AgromateAppBar.dart';

//import 'MainUIViewModel.dart';

class SearchPageView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final SharedPreferencesAsync prefs = Get.find();

    return FutureBuilder(
      future: checkLogin(prefs),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.data == false) {
          return Scaffold(
            body: Center(child: Text("Please login to continue.")),
          );
        }

        return Scaffold(
          body: Column(
            children: [
              AgromateAppBar(
                title: "Search for your favorite plants!",
                subTitle: "The adventure begins here.",
                children: SizedBox.shrink(),
                searchBar: true,
              ),
            ],
          ),
        );
      },
    );
  }
}
