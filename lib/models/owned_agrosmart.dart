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

/// Shown when a request about an agrosmart is rejected with a 403.
const agrosmartNotOwnedMessage =
    "This Agrosmart is no longer associated with your account.";

/// The backend answered 403 to a request about an agrosmart: it's not
/// associated with the user anymore, so the agrosmarts list is out of date.
class AgrosmartNotOwnedException implements Exception {
  final String macAddress;

  const AgrosmartNotOwnedException(this.macAddress);

  @override
  String toString() =>
      'AgrosmartNotOwnedException: $macAddress is not owned by the user';
}
