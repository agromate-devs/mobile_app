import 'dart:typed_data';

import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/widgets/permission_gate.dart';
import 'package:flutter/material.dart';

class PlantDetailHeader extends StatelessWidget {
  final Uint8List image;
  final VoidCallback onWishlistTap;

  const PlantDetailHeader({
    super.key,
    required this.image,
    required this.onWishlistTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 290,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: Image.memory(image, fit: BoxFit.cover).image,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 15,
          left: 15,
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.black),
            ),
          ),
        ),
        Positioned(
          bottom: 10,
          right: 10,
          child: PermissionGate(
            permission: Permission.wishlistCreate,
            child: FloatingActionButton(
              heroTag: 'wishlist_fab',
              onPressed: onWishlistTap,
              backgroundColor: const Color(0xFFE74C3C),
              child: const Icon(Icons.favorite, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
