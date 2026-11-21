import 'package:agromate/models/Plant.dart';
import 'package:flutter/material.dart';

class ColorPickerSelector extends StatelessWidget {
  final String title;
  final String description;
  final List<ColorName> colors;
  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;

  const ColorPickerSelector({
    super.key,
    required this.colors,
    required this.selectedColor,
    required this.onColorSelected,
    this.title = "Light Color",
    this.description = "Select the predominant color wavelength for lighting.",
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
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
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
                  color: Colors.amber[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.palette, color: Colors.amber[700], size: 20),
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
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: colors.map((color) {
              final isSelected = selectedColor == color.value;
              return GestureDetector(
                onTap: () => onColorSelected(color.value),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.value,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(color: Colors.black54, width: 3)
                        : Border.all(color: Colors.grey[300]!, width: 1),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.value.withValues(alpha: 0.4),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ]
                        : [],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
