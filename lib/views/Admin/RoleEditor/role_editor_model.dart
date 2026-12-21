import 'package:mobx/mobx.dart';

import '../../../models/user_permissions/user_permissions.dart';

part 'role_editor_model.g.dart';

class RoleEditorModel = _RoleEditorModel with _$RoleEditorModel;

abstract class _RoleEditorModel with Store {
  String name = '';
  String description = '';

  @observable
  ObservableSet<Permission> permissions = ObservableSet<Permission>();

  @action
  void setPermission(Permission permission, bool enabled) {
    if (enabled) {
      permissions.add(permission);
    } else {
      permissions.remove(permission);
    }
  }

  @action
  void setGroup(PermissionGroup group, bool enabled) {
    if (enabled) {
      permissions.addAll(group.permissions);
    } else {
      permissions.removeAll(group.permissions);
    }
  }
}
