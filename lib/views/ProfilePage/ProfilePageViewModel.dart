import 'package:agromate_mobile_app/views/login/LoginView.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePageViewModel {
  final SharedPreferencesAsync prefs;

  ProfilePageViewModel(this.prefs);

  Future<void> logout() async {
    await prefs.remove("authToken");
    Get.to(() => LoginView());
  }
}
