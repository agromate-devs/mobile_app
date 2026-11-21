import 'package:flutter/material.dart';

class NoAgrosmartSection extends StatelessWidget {
  const NoAgrosmartSection({super.key});

  @override
  Widget build(BuildContext context) => _buildNoAgrosmartSection();

  Widget _buildNoAgrosmartSection() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "You don't have any plants yet.",
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            "Please search for plants to add to your collection.",
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
