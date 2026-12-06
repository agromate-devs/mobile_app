import 'package:flutter/material.dart';

/// Small rounded label used in the admin cards (permissions count, roles...).
class InfoBadge extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color color;

  const InfoBadge(
    this.text, {
    super.key,
    this.icon,
    this.color = const Color(0xFF28C789),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
