import 'Plant.dart';

class OwnedAgrosmart {
  String macAddress;
  String? alias;
  Plant plant;

  OwnedAgrosmart({required this.macAddress, required this.plant, this.alias});
  
  static OwnedAgrosmart fromJson(Map<String, dynamic> json) {
    return OwnedAgrosmart(
      macAddress: json['macAddress'],
      alias: json['alias'],
      plant: Plant.fromJson({...json['plant'], ...json['plantConfig']}),
    );
  }
}
