import 'package:flutter/material.dart';

import '../../models/user.dart';
import '../../models/role.dart';
import 'RoleEditor/role_editor_view.dart';
import 'UserDetail/user_detail_view.dart';
import 'admin_model.dart';
import 'admin_repository.dart';

class AdminViewModel {
  final AdminModel adminModel = AdminModel();
  final AdminRepository _repository = AdminRepository();

  Future<void>? _firstLoad;

  // Downloaded once when the page is built, then with the pull to refresh
  Future<void> loadOnce() => _firstLoad ??= load();

  /// Downloads roles and users together: the user detail needs the roles to
  /// show where each permission comes from.
  Future<void> load() async {
    final (roles, users) = await (
      _repository.getRoles(),
      _repository.getUsers(),
    ).wait;
    if (!roles.success || !users.success) {
      adminModel.setLoadFailed();
      return;
    }
    adminModel.setData(roles.data!, users.data!);
  }

  /// Opens the role editor, for a new role when [role] is null. The lists
  /// are downloaded again if something changed.
  Future<void> openRoleEditor(BuildContext context, [Role? role]) async {
    final changed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => RoleEditorView(role: role)));
    if (changed == true) await load();
  }

  Future<void> openUserDetail(BuildContext context, User user) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => UserDetailView(user: user, roles: adminModel.roles),
      ),
    );
    if (changed == true) await load();
  }
}
