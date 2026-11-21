import 'package:flutter/material.dart';

class DifficultyStars extends StatelessWidget {
  final int difficultyLevel;
  final ValueChanged<int> onDifficultyChanged;

  const DifficultyStars({
    super.key,
    required this.difficultyLevel,
    required this.onDifficultyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: List.generate(
                5,
                (index) => GestureDetector(
                  onTap: () => onDifficultyChanged(index + 1),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(
                      index < difficultyLevel ? Icons.star : Icons.star_border,
                      color: index < difficultyLevel
                          ? Colors.amber
                          : Colors.grey[400],
                      size: 32,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
