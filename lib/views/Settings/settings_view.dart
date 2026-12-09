import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/utils.dart';
import 'package:agromate/views/Settings/settings_view_model.dart';
import 'package:agromate/widgets/permission_gate.dart';
import 'package:flutter/material.dart';

class SettingsView extends StatelessWidget {
  static const verticalSpacing = 20.0;
  final SettingsViewModel viewModel = SettingsViewModel();

  SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        children: [
          PermissionGate(
            permission: Permission.userUpdate,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text("Change username"),
                  onTap: () {
                    viewModel.changeUsername(context);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text("Change email"),
                  onTap: () {
                    viewModel.changeEmail(context);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.key_outlined),
                  title: const Text("Change password"),
                  onTap: () {
                    viewModel.changePassword(context);
                  },
                ),
                const Divider(),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language_outlined),
            title: const Text("Set language"),
            onTap: () {
              showAlert(
                context,
                title: "Not implemented",
                message: "This feature is not implemented yet.",
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.language_outlined),
            title: const Text("Change metric units"),
            onTap: () {
              showAlert(
                context,
                title: "Not implemented",
                message: "This feature is not implemented yet.",
              );
            },
          ),
          PermissionGate(
            permission: Permission.userDelete,
            child: Column(
              children: [
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded),
                  title: const Text("Delete account"),
                  onTap: () {
                    viewModel.deleteAccount(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
