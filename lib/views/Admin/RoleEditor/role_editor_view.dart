import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../models/role.dart';
import '../../../models/user_permissions/user_permissions.dart';
import '../../../utils.dart';
import '../../../widgets/agromate_button.dart';
import '../widgets/admin_card.dart';
import '../widgets/permission_group_card.dart';
import '../widgets/section_title.dart';
import 'role_editor_view_model.dart';

/// Creates a role, or edits [role] when given. Returns true when the role
/// changed, so the list is downloaded again.
class RoleEditorView extends StatelessWidget {
  final RoleEditorViewModel _viewModel;

  RoleEditorView({super.key, Role? role})
    : _viewModel = RoleEditorViewModel(role);

  @override
  Widget build(BuildContext context) {
    final model = _viewModel.roleEditorModel;

    return Scaffold(
      appBar: AppBar(title: Text(_viewModel.isNew ? "New role" : "Edit role")),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          const SectionTitle("Role info"),
          AdminCard(
            child: Form(
              key: _viewModel.formKey,
              autovalidateMode: AutovalidateMode.onUnfocus,
              child: Column(
                children: [
                  TextFormField(
                    initialValue: model.name,
                    enabled: _viewModel.canRename,
                    decoration: InputDecoration(
                      labelText: "Name",
                      helperText: _viewModel.canRename
                          ? null
                          : "Protected role: it can't be renamed",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    autocorrect: false,
                    onChanged: (value) => model.name = value,
                    validator: isValidStringValidator,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: model.description,
                    decoration: InputDecoration(
                      labelText: "Description (optional)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    onChanged: (value) => model.description = value,
                  ),
                ],
              ),
            ),
          ),
          Observer(
            builder: (_) => SectionTitle(
              "Permissions",
              trailing: "${model.permissions.length} enabled",
            ),
          ),
          if (!_viewModel.canEditPermissions)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                "The admin role always has every permission.",
                style: TextStyle(color: Colors.black54),
              ),
            ),
          for (final group in PermissionGroup.values)
            Observer(
              builder: (_) => PermissionGroupCard(
                group: group,
                onAllChanged: _viewModel.canEditPermissions
                    ? (enabled) => model.setGroup(group, enabled)
                    : null,
                switches: [
                  for (final permission in group.permissions)
                    PermissionSwitch(
                      permission: permission,
                      value: model.permissions.contains(permission),
                      onChanged: _viewModel.canEditPermissions
                          ? (enabled) =>
                                model.setPermission(permission, enabled)
                          : null,
                    ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              if (_viewModel.canDelete) ...[
                Expanded(
                  child: AgromateButton(
                    text: "Delete",
                    icon: Icons.delete_outline,
                    color: Colors.red,
                    onPressed: () => _viewModel.delete(context),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: AgromateButton(
                  text: _viewModel.isNew ? "Create" : "Save",
                  icon: Icons.check,
                  onPressed: () => _viewModel.save(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
