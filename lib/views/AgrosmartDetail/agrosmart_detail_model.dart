import 'package:agromate/models/Plant.dart';
import 'package:agromate/models/owned_agrosmart.dart';

class AgrosmartDetailModel {
  final OwnedAgrosmart _agrosmart;
  String _alias = "";
  bool _aliasChanged = false;

  AgrosmartDetailModel({required OwnedAgrosmart agrosmart})
    : _agrosmart = agrosmart;

  String get macAddress => _agrosmart.macAddress;

  Plant get plant => _agrosmart.plant;

  String get alias => _alias;

  bool get aliasChanged => _aliasChanged;

  void setAlias(String alias) {
    _alias = alias;
  }

  void setAliasChanged(bool aliasChanged) {
    _aliasChanged = aliasChanged;
  }
}
