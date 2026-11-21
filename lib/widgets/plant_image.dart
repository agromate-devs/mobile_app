import 'dart:typed_data';

import 'package:agromate/utils/plant_image_repository.dart';
import 'package:flutter/material.dart';

import '../models/app_caches.dart';

/// Square image of a plant, loaded through the [PlantImageCache].
class PlantImage extends StatelessWidget {
  final String image;
  final double size;

  const PlantImage({super.key, required this.image, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: FutureBuilder<Uint8List?>(
          // FutureBuilder keeps the previous data when the future changes
          key: ValueKey(image),
          future: PlantImageRepository.fetchCachedImageWithAuth(image),
          builder: (context, snapshot) {
            if (snapshot.data != null) {
              return Image.memory(snapshot.data!, fit: BoxFit.cover);
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else {
              return Center(
                child: Icon(
                  Icons.local_florist,
                  size: size,
                  color: Colors.grey[400],
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
