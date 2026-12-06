import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../models/user.dart';
import '../../../models/role.dart';
import '../../../models/user_permissions/user_permissions.dart';
import '../widgets/admin_card.dart';
import '../widgets/permission_group_card.dart';
import '../widgets/section_title.dart';
import '../widgets/user_card.dart';
import 'user_detail_view_model.dart';

/// Roles and permissions of a user. Returns true when they changed, so the
/// users list is downloaded again.
class UserDetailView extends StatelessWidget {
  final UserDetailViewModel _viewModel;

  UserDetailView({super.key, required User user, required List<Role> roles})
    : _viewModel = UserDetailViewModel(user, roles);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // The system back goes through here too, so the list gets the result
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) Navigator.of(context).pop(_viewModel.changed);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("User")),
        body: Observer(
          builder: (_) {
            final user = _viewModel.user;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                const SizedBox(height: 20),
                _buildHeader(user),
                const SectionTitle("Roles"),
                _buildRoles(context, user),
                SectionTitle(
                  "Effective permissions",
                  trailing: "${_effectiveCount()} total",
                ),
                for (final group in PermissionGroup.values)
                  PermissionGroupCard(
                    group: group,
                    switches: [
                      for (final permission in group.permissions)
                        _permissionSwitch(context, user, permission),
                    ],
                  ),
                const Text(
                  "Permissions from a role can only be removed by changing "
                  "the roles. The switches grant or revoke the permissions "
                  "given directly to the user.",
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(User user) {
    return AdminCard(
      child: Row(
        children: [
          UserAvatar(username: user.username, radius: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.username,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                Text(user.email, style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoles(BuildContext context, User user) {
    return AdminCard(
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final role in user.roles)
              InputChip(
                label: Text(role),
                onDeleted: () => _viewModel.removeRole(context, role),
              ),
            ActionChip(
              avatar: const Icon(Icons.add),
              label: const Text("Assign role"),
              onPressed: () => _viewModel.assignRoles(context),
            ),
          ],
        ),
      ),
    );
  }

  // On if granted by a role (not changeable here) or directly (the switch
  // revokes it), off otherwise (the switch grants it directly)
  PermissionSwitch _permissionSwitch(
    BuildContext context,
    User user,
    Permission permission,
  ) {
    final fromRoles = _viewModel.rolesGranting(permission);
    final direct = user.directPermissions.contains(permission);
    final sources = [
      if (fromRoles.isNotEmpty) "From role: ${fromRoles.join(', ')}",
      if (direct) "Granted directly",
    ];

    return PermissionSwitch(
      permission: permission,
      value: direct || fromRoles.isNotEmpty,
      subtitle: sources.isEmpty ? null : sources.join(" · "),
      onChanged: fromRoles.isNotEmpty && !direct
          ? null
          : (granted) =>
                _viewModel.setDirectPermission(context, permission, granted),
    );
  }

  int _effectiveCount() => Permission.values
      .where(
        (permission) =>
            _viewModel.user.directPermissions.contains(permission) ||
            _viewModel.rolesGranting(permission).isNotEmpty,
      )
      .length;
}
