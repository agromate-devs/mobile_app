import 'package:flutter/material.dart';

import '../../../models/user_permissions/user_permissions.dart';
import 'admin_card.dart';
import 'admin_switch_theme.dart';

/// State of a permission switch in a [PermissionGroupCard].
class PermissionSwitch {
  final Permission permission;
  final bool value;

  // Null disables the switch
  final ValueChanged<bool>? onChanged;
  final String? subtitle;

  const PermissionSwitch({
    required this.permission,
    required this.value,
    this.onChanged,
    this.subtitle,
  });
}

/// Card with a switch for each permission of a [PermissionGroup], used by
/// the role editor and the user detail. With [onAllChanged] the header has a
/// switch that turns on/off the whole group.
class PermissionGroupCard extends StatelessWidget {
  final PermissionGroup group;
  final List<PermissionSwitch> switches;
  final ValueChanged<bool>? onAllChanged;

  const PermissionGroupCard({
    super.key,
    required this.group,
    required this.switches,
    this.onAllChanged,
  });

  static const _titleColor = Color(0xFF1E3A5F);

  @override
  Widget build(BuildContext context) {
    final enabled = switches.where((item) => item.value).length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AdminCard(
        padding: EdgeInsets.zero,
        child: SwitchTheme(
          data: adminSwitchTheme,
          child: Column(
            children: [
              ListTile(
                title: Text(
                  group.label,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: _titleColor,
                  ),
                ),
                subtitle: Text("$enabled of ${switches.length} enabled"),
                trailing: onAllChanged == null
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "All",
                            style: TextStyle(color: Colors.grey),
                          ),
                          Switch(
                            value: enabled == switches.length,
                            onChanged: onAllChanged,
                          ),
                        ],
                      ),
              ),
              const Divider(height: 1),
              for (final item in switches)
                SwitchListTile(
                  title: Text(item.permission.label),
                  subtitle: item.subtitle == null ? null : Text(item.subtitle!),
                  value: item.value,
                  onChanged: item.onChanged,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
