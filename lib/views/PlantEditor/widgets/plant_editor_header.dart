import 'dart:convert';

import 'package:agromate/widgets/agromate_button.dart';
import 'package:flutter/material.dart';

class PlantEditorHeader extends StatelessWidget {
  final String plantImage;
  final VoidCallback onUploadPhoto;

  const PlantEditorHeader({
    super.key,
    required this.plantImage,
    required this.onUploadPhoto,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: plantImage.isNotEmpty
          ? GestureDetector(
              onTap: onUploadPhoto,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  base64Decode(plantImage),
                  width: 150,
                  height: 150,
                  fit: BoxFit.cover,
                ),
              ),
            )
          : AgromateButton(
              text: "Upload a photo",
              icon: Icons.photo_camera,
              onPressed: onUploadPhoto,
            ),
    );
  }
}
