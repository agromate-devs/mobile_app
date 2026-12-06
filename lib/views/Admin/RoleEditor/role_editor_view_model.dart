import 'package:flutter/material.dart';
import 'package:synchronized/synchronized.dart';

import '../../../models/role.dart';
import '../../../models/user_permissions/user_permissions.dart';
import '../../../utils.dart';
import '../admin_repository.dart';
import 'role_editor_model.dart';

class RoleEditorViewModel {
  final RoleEditorModel roleEditorModel = RoleEditorModel();
  final AdminRepository _repository = AdminRepository();
  final formKey = GlobalKey<FormState>();

  // One save or delete at a time: a second tap while running is ignored
  final _lock = Lock();

  // Null when creating a new role
  final Role? role;

  RoleEditorViewModel(this.role) {
    roleEditorModel.name = role?.name ?? '';
    roleEditorModel.description = role?.description ?? '';
    roleEditorModel.permissions.addAll(role?.permissions ?? {});
  }

  bool get isNew => role == null;

  bool get canRename => role == null || !role!.isProtected;

  bool get canEditPermissions => role == null || !role!.isAdmin;

  bool get canDelete => role != null && !role!.isProtected;

  /// Creates or updates the role and closes the page returning true.
  Future<void> save(BuildContext context) async {
    if (_lock.locked) return;
    await _lock.synchronized(() => _save(context));
  }

  Future<void> _save(BuildContext context) async {
    if (!formKey.currentState!.validate()) return;
    if (roleEditorModel.permissions.isEmpty) {
      await showAlert(
        context,
        title: "No permissions",
        message: "Enable at least one permission for the role.",
      );
      return;
    }

    final name = roleEditorModel.name.trim();
    final description = roleEditorModel.description.trim();
    final permissions = roleEditorModel.permissions.toSet();

    final response = isNew
        ? await _repository.createRole(
            name,
            description.isEmpty ? null : description,
            permissions,
          )
        : await _repository.editRole(
            role!.name,
            newName: name != role!.name ? name : null,
            description: description.isEmpty ? null : description,
            // Only if changed
            permissions: _samePermissions(permissions) ? null : permissions,
          );

    if (!context.mounted) return;
    if (response.success) {
      Navigator.of(context).pop(true);
    } else {
      await _showError(context, response, "Failed to save the role");
    }
  }

  /// Asks for confirmation, deletes the role and closes the page.
  Future<void> delete(BuildContext context) async {
    if (_lock.locked) return;
    await _lock.synchronized(() => _delete(context));
  }

  Future<void> _delete(BuildContext context) async {
    if (role!.userCount > 0) {
      await showAlert(
        context,
        title: "Role in use",
        message:
            "${role!.name} is assigned to ${role!.userCount} user(s). "
            "Remove it from them before deleting it.",
      );
      return;
    }

    var confirmed = false;
    await showAlert(
      context,
      title: "Delete role",
      message:
          "Do you really want to delete ${role!.name}? This can't be undone.",
      confirmText: "Delete",
      onCancel: () {},
      onProceed: () => confirmed = true,
    );
    if (!confirmed || !context.mounted) return;

    final response = await _repository.deleteRole(role!.name);

    if (!context.mounted) return;
    if (response.success) {
      Navigator.of(context).pop(true);
    } else {
      await _showError(context, response, "Failed to delete the role");
    }
  }

  bool _samePermissions(Set<Permission> permissions) =>
      role != null &&
      permissions.length == role!.permissions.length &&
      permissions.containsAll(role!.permissions);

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
