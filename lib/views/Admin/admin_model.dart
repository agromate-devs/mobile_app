import 'package:mobx/mobx.dart';

import '../../models/user.dart';
import '../../models/role.dart';
import '../../utils.dart';

part 'admin_model.g.dart';

enum AdminTab { roles, users }

class AdminModel = _AdminModel with _$AdminModel;

abstract class _AdminModel with Store {
  @observable
  List<Role> roles = <Role>[];

  @observable
  List<User> users = <User>[];

  @observable
  AdminTab tab = AdminTab.roles;

  @observable
  String query = '';

  // True when the last download failed
  @observable
  bool loadFailed = false;

  @computed
  List<Role> get filteredRoles => filterByQuery(roles, query, (r) => r.name);

  @computed
  List<User> get filteredUsers =>
      filterByQuery(users, query, (u) => '${u.username} ${u.email}');

  @action
  void setData(List<Role> newRoles, List<User> newUsers) {
    roles = newRoles;
    users = newUsers;
    loadFailed = false;
  }

  @action
  void setLoadFailed() {
    loadFailed = true;
  }

  @action
  void setTab(AdminTab newTab) {
    tab = newTab;
  }

  @action
  void setQuery(String newQuery) {
    query = newQuery;
  }
}
