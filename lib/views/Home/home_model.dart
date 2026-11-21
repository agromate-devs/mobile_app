import 'package:agromate/models/owned_agrosmart.dart';
import 'package:mobx/mobx.dart';

part 'home_model.g.dart';

class HomePageModel = _HomeModel with _$HomePageModel;

abstract class _HomeModel with Store {
  String _username = "";

  String get username => _username;

  void setUsername(String value) {
    _username = value;
  }

  @observable
  List<OwnedAgrosmart> agrosmarts = <OwnedAgrosmart>[];

  // MobX reacts only to assignments
  @action
  void addAgrosmart(OwnedAgrosmart agrosmart) {
    agrosmarts = [...agrosmarts, agrosmart];
  }

  @action
  void clearAgrosmarts() {
    agrosmarts = <OwnedAgrosmart>[];
  }

  @action
  void setAgrosmarts(List<OwnedAgrosmart> newAgrosmarts) {
    agrosmarts = newAgrosmarts;
  }
}
