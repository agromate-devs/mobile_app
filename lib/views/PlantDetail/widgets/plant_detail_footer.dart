import 'package:agromate/utils.dart';
import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/widgets/permission_gate.dart';
import 'package:flutter/material.dart';

class PlantDetailFooter extends StatelessWidget {
  final VoidCallback onPlantTap;

  const PlantDetailFooter({super.key, required this.onPlantTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              showAlert(
                context,
                title: "Feature not implemented yet",
                message: "This feature is not implemented yet",
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2ECC71),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Buy seeds'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PermissionGate(
            permission: Permission.agrosmartCreate,
            // Disabled instead of hidden, to keep the footer layout
            fallback: const ElevatedButton(
              onPressed: null,
              child: Text('Plant'),
            ),
            child: ElevatedButton(
              onPressed: onPlantTap,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Plant'),
            ),
          ),
        ),
      ],
    );
  }
}
