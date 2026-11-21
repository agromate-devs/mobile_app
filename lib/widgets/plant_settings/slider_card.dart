import 'package:flutter/material.dart';

class SliderCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final int value;
  final String unit;
  final String subText;
  final Color iconBackColor;

  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const SliderCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onChanged,
    required this.value,
    required this.unit,
    required this.subText,
    required this.iconBackColor,
    this.min = 1,
    this.max = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBackColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
              ),
              Text(
                "${value} ${unit}",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color,
              inactiveTrackColor: Colors.grey[200],
              thumbColor: color,
              overlayColor: color.withValues(alpha: 0.2),
              trackHeight: 6.0,
            ),
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: (max - min).round(),
              onChanged: (newValue) {
                onChanged(newValue.round());
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subText,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
