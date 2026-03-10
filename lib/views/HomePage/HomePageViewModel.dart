import 'package:agromate_mobile_app/views/HomePage/HomePageModel.dart';

class HomePageViewModel {
  HomePageModel homePageModel = HomePageModel();
  late Map<String, dynamic> jwt;

  void setJWT(Map<String, dynamic> token) {
    jwt = token;
    homePageModel.setUsername(jwt['username']);
  }

  String get username => homePageModel.username;
}
