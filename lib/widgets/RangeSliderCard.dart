import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RangeSliderCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Rx<RangeValues> value;
  final String unit;
  final double min;
  final double max;

  final Function(RangeValues) onChanged;

  const RangeSliderCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onChanged,
    required this.value,
    required this.unit,
    this.min = 0,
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
                  color: Colors.orange[50], // Slightly orange for temperature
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
              Obx(
                () => Text(
                  "${value.value.start.round()} - ${value.value.end.round()}$unit",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(
            () => SliderTheme(
              data: SliderTheme.of(Get.context!).copyWith(
                activeTrackColor: color,
                inactiveTrackColor: Colors.grey[200],
                thumbColor: color,
                overlayColor: color.withValues(alpha: 0.2),
                trackHeight: 6.0,
                rangeThumbShape: const RoundRangeSliderThumbShape(
                  enabledThumbRadius: 10,
                ),
              ),
              child: RangeSlider(
                values: value.value,
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Optimal range for healthy plant development.",
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
