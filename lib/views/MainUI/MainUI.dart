import 'package:agromate_mobile_app/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'MainUIViewModel.dart';

class MainUI extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final SharedPreferencesAsync prefs = Get.find();
    final MainUIViewModel mainUIViewModel = MainUIViewModel();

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
          body: Center(
            child: Obx(() => Center(child: mainUIViewModel.currentPage)),
          ),
          bottomNavigationBar: Obx(
            () => BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
                BottomNavigationBarItem(
                  icon: Icon(Icons.search),
                  label: 'Search',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.favorite),
                  label: 'Favorite',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
              currentIndex: mainUIViewModel.currentIndex,
              onTap: (index) {
                mainUIViewModel.setCurrentIndex(index);
              },
            ),
          ),
        );
      },
    );
  }
}
