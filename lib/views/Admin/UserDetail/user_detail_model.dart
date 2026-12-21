import 'package:mobx/mobx.dart';

import '../../../models/user.dart';

part 'user_detail_model.g.dart';

class UserDetailModel = _UserDetailModel with _$UserDetailModel;

abstract class _UserDetailModel with Store {
  _UserDetailModel(this.user);

  // Replaced after every successful change
  @observable
  User user;

  @action
  void setUser(User newUser) {
    user = newUser;
  }
}
