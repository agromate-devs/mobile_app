import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/widgets/agromate_button.dart';
import 'package:agromate/widgets/permission_gate.dart';
import 'package:flutter/material.dart';

class ActionButtons extends StatelessWidget {
  static const double verticalSpacing = 16;

  final VoidCallback onHydrate;
  final VoidCallback onHumidify;
  final VoidCallback onModify;
  final VoidCallback onChangeAlias;
  final VoidCallback onSystemInfo;

  const ActionButtons({
    super.key,
    required this.onHydrate,
    required this.onHumidify,
    required this.onModify,
    required this.onChangeAlias,
    required this.onSystemInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        children: [
          _button(
            Permission.agrosmartControl,
            'Hydrate Now',
            Icons.water_rounded,
            Colors.blue,
            onHydrate,
          ),
          _button(
            Permission.agrosmartControl,
            'Humidify Now',
            Icons.water_drop_rounded,
            Colors.blue,
            onHumidify,
          ),
          _button(
            Permission.agrosmartUpdate,
            'Modify',
            Icons.mode,
            const Color(0xFF2ECC71),
            onModify,
          ),
          _button(
            Permission.agrosmartUpdate,
            'Set alias',
            Icons.mode,
            const Color(0xFF2ECC71),
            onChangeAlias,
          ),
          // System info, update and reboot all go through agrosmart_control
          _button(
            Permission.agrosmartControl,
            'System info',
            Icons.info,
            const Color(0xFF00B388),
            onSystemInfo,
          ),
        ],
      ),
    );
  }

  // Hidden together with its spacing when the user doesn't have [permission]
  Widget _button(
    Permission permission,
    String text,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return PermissionGate(
      permission: permission,
      child: Padding(
        padding: const EdgeInsets.only(bottom: verticalSpacing),
        child: SizedBox(
          width: double.infinity,
          child: AgromateButton(
            text: text,
            icon: icon,
            onPressed: onPressed,
            color: color,
          ),
        ),
      ),
    );
  }
}
