import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';

import '../../../models/user.dart';
import '../../../models/role.dart';
import '../../../models/user_permissions/user_permissions.dart';
import '../../../utils.dart';
import '../admin_repository.dart';
import 'user_detail_model.dart';
import 'widgets/assign_roles_sheet.dart';

class UserDetailViewModel {
  final UserDetailModel userDetailModel;
  final AdminRepository _repository = AdminRepository();

  // All the roles, to know which permissions each role of the user grants
  final List<Role> roles;

  // Returned when the page is closed, so the users list is downloaded again
  bool changed = false;

  // One change at a time: a tap while a request is running is ignored
  final _lock = Lock();

  UserDetailViewModel(User user, this.roles)
    : userDetailModel = UserDetailModel(user);

  User get user => userDetailModel.user;

  /// Roles of the user that grant [permission].
  List<String> rolesGranting(Permission permission) => [
    for (final role in roles)
      if (user.roles.contains(role.name) &&
          role.permissions.contains(permission))
        role.name,
  ];

  /// Grants or revokes [permission] directly to the user. The permissions of
  /// the roles aren't affected.
  Future<void> setDirectPermission(
    BuildContext context,
    Permission permission,
    bool granted,
  ) async {
    if (_lock.locked) return;
    await _lock.synchronized(() async {
      final response = granted
          ? await _repository.grantPermission(user.username, permission)
          : await _repository.revokePermission(user.username, permission);

      if (response.success) {
        final permissions = {...user.directPermissions};
        granted ? permissions.add(permission) : permissions.remove(permission);
        _update(user.copyWith(directPermissions: permissions));
      } else if (context.mounted) {
        await _showError(context, response, "Failed to change the permission");
      }
    });
  }

  Future<void> removeRole(BuildContext context, String roleName) =>
      _setRoles(context, user.roles.where((r) => r != roleName).toList());

  /// Opens the sheet to choose the roles of the user.
  Future<void> assignRoles(BuildContext context) async {
    final selected = await showAssignRolesSheet(
      context,
      username: user.username,
      roles: roles,
      selected: user.roles.toSet(),
    );
    if (selected == null || !context.mounted) return;
    await _setRoles(context, selected);
  }

  Future<void> _setRoles(BuildContext context, List<String> newRoles) async {
    if (_lock.locked) return;
    await _lock.synchronized(() async {
      final response = await _repository.setUserRoles(user.username, newRoles);

      if (response.success) {
        _update(user.copyWith(roles: newRoles..sort()));
      } else if (context.mounted) {
        // E.g. an admin removing the admin role from themselves
        await _showError(context, response, "Failed to change the roles");
      }
    });
  }

  void _update(User newUser) {
    userDetailModel.setUser(newUser);
    changed = true;
  }

  Future<void> _showError(
    BuildContext context,
    AdminResponse response,
    String title,
  ) async {
    // The 403 alert has already been shown by AuthenticatedHttpClient
    if (response.forbidden) return;
    await showAlert(
      context,
      title: title,
      message: response.message ?? "An error occurred. Please try again.",
    );
  }
}
