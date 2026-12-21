import 'package:flutter/material.dart';

import '../../../models/role.dart';
import 'admin_card.dart';
import 'info_badge.dart';

class RoleCard extends StatelessWidget {
  final Role role;
  final VoidCallback onTap;

  const RoleCard({super.key, required this.role, required this.onTap});

  static const _iconSize = 40.0;

  @override
  Widget build(BuildContext context) {
    final users = role.userCount == 1 ? "1 user" : "${role.userCount} users";

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AdminCard(
        onTap: onTap,
        child: Row(
          children: [
            // Same icon box as the webcam list
            Container(
              width: _iconSize,
              height: _iconSize,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.key, color: Color(0xFF28C789)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  if (role.description != null)
                    Text(
                      role.description!,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      InfoBadge("${role.permissions.length} permissions"),
                      InfoBadge(users, icon: Icons.group, color: Colors.grey),
                      if (role.isProtected)
                        const InfoBadge(
                          "Protected",
                          icon: Icons.lock,
                          color: Colors.orange,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
