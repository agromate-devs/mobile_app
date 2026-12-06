import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../widgets/agromate_app_bar.dart';
import '../../widgets/no_connection_view.dart';
import 'admin_model.dart';
import 'admin_view_model.dart';
import 'widgets/role_card.dart';
import 'widgets/user_card.dart';

/// Administration section: roles and users, shown only to admins.
class AdminView extends StatelessWidget {
  final AdminViewModel _viewModel = AdminViewModel();

  AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final model = _viewModel.adminModel;

    return Scaffold(
      body: Column(
        children: [
          AgromateAppBar(
            title: "Administration",
            subTitle: "Manage roles and permissions",
            searchBar: true,
            searchHint: "Search roles or users",
            onSearchChanged: model.setQuery,
            // Same add button as the webcams page, only for the roles
            child: Observer(
              builder: (_) => model.tab == AdminTab.roles
                  ? IconButton(
                      icon: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 30,
                      ),
                      onPressed: () => _viewModel.openRoleEditor(context),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Observer(
              builder: (_) => SegmentedButton<AdminTab>(
                segments: const [
                  ButtonSegment(
                    value: AdminTab.roles,
                    label: Text("Roles"),
                    icon: Icon(Icons.key),
                  ),
                  ButtonSegment(
                    value: AdminTab.users,
                    label: Text("Users"),
                    icon: Icon(Icons.group),
                  ),
                ],
                selected: {model.tab},
                onSelectionChanged: (selected) => model.setTab(selected.first),
                showSelectedIcon: false,
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: _viewModel.loadOnce(),
              builder: (context, snapshot) => Observer(
                builder: (_) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (model.loadFailed) {
                    return NoConnectionView(
                      onRetry: _viewModel.load,
                      icon: Icons.cloud_off_rounded,
                      title: "Failed to load",
                      message: "Roles and users couldn't be downloaded.",
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: _viewModel.load,
                    child: model.tab == AdminTab.roles
                        ? _buildRoles(context, model)
                        : _buildUsers(context, model),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoles(BuildContext context, AdminModel model) {
    final roles = model.filteredRoles;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: roles.length,
      itemBuilder: (context, index) => RoleCard(
        role: roles[index],
        onTap: () => _viewModel.openRoleEditor(context, roles[index]),
      ),
    );
  }

  Widget _buildUsers(BuildContext context, AdminModel model) {
    final users = model.filteredUsers;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (context, index) => UserCard(
        user: users[index],
        onTap: () => _viewModel.openUserDetail(context, users[index]),
      ),
    );
  }
}
