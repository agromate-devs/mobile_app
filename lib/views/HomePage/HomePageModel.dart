import 'package:agromate_mobile_app/models/Plant.dart';
import 'package:get/get.dart';

class OwnedAgrosmart {
  String macAddress;
  Plant plant;

  OwnedAgrosmart({required this.macAddress, required this.plant});

  static OwnedAgrosmart fromJson(Map<String, dynamic> json) {
    return OwnedAgrosmart(
      macAddress: json['macAddress'],
      plant: Plant.fromJson({...json['plant'], ...json['plantConfig']}),
    );
  }
}

class HomePageModel {
  String _username = "";
  RxList<OwnedAgrosmart> agrosmarts = <OwnedAgrosmart>[].obs;

  String get username => _username;

  void setUsername(String value) {
    _username = value;
  }

  void addAgrosmart(OwnedAgrosmart agrosmart) {
    agrosmarts.add(agrosmart);
  }
}
