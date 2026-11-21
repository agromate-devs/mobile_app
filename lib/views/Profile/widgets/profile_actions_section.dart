import 'package:flutter/material.dart';

import 'setting_card.dart';

class ProfileActionsSection extends StatelessWidget {
  const ProfileActionsSection({
    super.key,
    required this.onSettingsTap,
    required this.onHelpTap,
  });

  final VoidCallback onSettingsTap;
  final VoidCallback onHelpTap;

  @override
  Widget build(BuildContext context) {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: 1,
      ),
      children: [
        SettingCard(
          title: "App settings",
          icon: Icons.settings,
          onTap: onSettingsTap,
        ),
        SettingCard(title: "Help", icon: Icons.help, onTap: onHelpTap),
      ],
    );
  }
}
