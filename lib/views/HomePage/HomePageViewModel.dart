import 'package:agromate_mobile_app/views/HomePage/HomePageModel.dart';
import 'package:agromate_mobile_app/views/HomePage/HomePageProvider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../AgrosmartDetail/AgrosmartDetailView.dart';

class HomePageViewModel {
  HomePageModel homePageModel = HomePageModel();
  late Map<String, dynamic> jwt;
  HomePageProvider homePageProvider = HomePageProvider();
  final SharedPreferencesAsync prefs = Get.find();

  Future<void> getAgrosmarts() async {
    final result = await homePageProvider.getAgrosmarts(prefs);

    // Empty list before adding new items to avoid duplicates
    homePageModel.agrosmarts.removeRange(0, homePageModel.agrosmarts.length);

    if (result.isNotEmpty) {
      final List<dynamic> agrosmartsJson = result as List<dynamic>;
      for (var agrosmartJson in agrosmartsJson) {
        debugPrint("Adding agrosmart: $agrosmartJson");
        homePageModel.addAgrosmart(OwnedAgrosmart.fromJson(agrosmartJson));
      }
    }
  }

  void init(Map<String, dynamic> token) async {
    jwt = token;
    homePageModel.setUsername(jwt['username']);
    await getAgrosmarts();
  }

  String get username => homePageModel.username;

  List<OwnedAgrosmart> get agrosmarts => homePageModel.agrosmarts;

  Future<dynamic> getMetricsForAgrosmart(String macAddress) async {
    return await homePageProvider.getAgrosmarMetrics(macAddress, prefs);
  }

  void goToAgrosmartDetail(OwnedAgrosmart agrosmart) {
    Get.to(() => AgrosmartDetailView(agrosmart: agrosmart));
  }

  Future<void> refreshAgrosmarts() async {}
}
