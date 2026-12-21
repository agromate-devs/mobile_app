import 'package:flutter/material.dart';

import '../../../models/user.dart';
import 'admin_card.dart';
import 'info_badge.dart';

class UserCard extends StatelessWidget {
  final User user;
  final VoidCallback onTap;

  const UserCard({super.key, required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final direct = user.directPermissions.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AdminCard(
        onTap: onTap,
        child: Row(
          children: [
            UserAvatar(username: user.username),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.username,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  Text(
                    user.email,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final role in user.roles) InfoBadge(role),
                      if (user.roles.isEmpty)
                        const InfoBadge("No roles", color: Colors.grey),
                      if (direct > 0)
                        InfoBadge("+$direct direct", color: Colors.blue),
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

/// Circle with the initial of the user, used by the users list and detail.
class UserAvatar extends StatelessWidget {
  final String username;
  final double radius;

  const UserAvatar({super.key, required this.username, this.radius = 22});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFF56D99A),
      child: Text(
        username.isEmpty ? "?" : username[0].toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }
}
