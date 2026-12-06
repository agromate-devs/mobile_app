import 'package:flutter/material.dart';

import '../../../../models/role.dart';
import '../../../../widgets/agromate_button.dart';
import '../../widgets/admin_switch_theme.dart';

/// Bottom sheet with a switch for each role. Returns the selected role
/// names, or null if it was closed without saving.
Future<List<String>?> showAssignRolesSheet(
  BuildContext context, {
  required String username,
  required List<Role> roles,
  required Set<String> selected,
}) {
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) =>
        _AssignRolesSheet(username: username, roles: roles, selected: selected),
  );
}

class _AssignRolesSheet extends StatefulWidget {
  final String username;
  final List<Role> roles;
  final Set<String> selected;

  const _AssignRolesSheet({
    required this.username,
    required this.roles,
    required this.selected,
  });

  @override
  State<_AssignRolesSheet> createState() => _AssignRolesSheetState();
}

class _AssignRolesSheetState extends State<_AssignRolesSheet> {
  // Local copy: the user's roles change only after saving
  late final Set<String> _selected = {...widget.selected};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SwitchTheme(
        data: adminSwitchTheme,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Assign roles",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A5F),
                ),
              ),
              Text(
                "to ${widget.username}",
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final role in widget.roles)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(role.name),
                        subtitle: role.description == null
                            ? null
                            : Text(role.description!),
                        value: _selected.contains(role.name),
                        onChanged: (enabled) => setState(() {
                          enabled
                              ? _selected.add(role.name)
                              : _selected.remove(role.name);
                        }),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: AgromateButton(
                  text: "Save",
                  icon: Icons.check,
                  onPressed: () =>
                      Navigator.of(context).pop(_selected.toList()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
