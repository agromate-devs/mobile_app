import 'package:flutter/material.dart';

class PlantInfoSection extends StatelessWidget {
  final String plantName;
  final String plantDescription;
  final String imageCopyright;
  final ValueChanged<String> onPlantNameChanged;
  final ValueChanged<String> onPlantDescriptionChanged;
  final ValueChanged<String> onImageCopyrightChanged;

  const PlantInfoSection({
    super.key,
    required this.plantName,
    required this.plantDescription,
    required this.imageCopyright,
    required this.onPlantNameChanged,
    required this.onPlantDescriptionChanged,
    required this.onImageCopyrightChanged,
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
          children: [
            TextFormField(
              initialValue: plantName,
              decoration: InputDecoration(
                labelText: "Plant name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: onPlantNameChanged,
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return "Name cannot be empty";
                }

                if (RegExp(r'[^a-zA-Z0-9 ]').hasMatch(val)) {
                  return "Name can contain only letters, numbers and spaces";
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: plantDescription,
              decoration: InputDecoration(
                labelText: "Plant description",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: onPlantDescriptionChanged,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: imageCopyright,
              decoration: InputDecoration(
                labelText: "Image copyright. e.g. Wikipedia",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: onImageCopyrightChanged,
            ),
          ],
        ),
      ),
    );
  }
}
