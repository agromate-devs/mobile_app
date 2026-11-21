import 'dart:convert';

import 'package:flutter/material.dart';

class ProfileImageWidget extends StatelessWidget {
  const ProfileImageWidget({
    super.key,
    required this.profileImage,
    required this.onTap,
  });

  final String profileImage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 40, 0, 0),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF56D99A),
            width: 3,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: InkWell(
            onTap: onTap,
            child: profileImage.isEmpty
                ? const CircleAvatar(
                    radius: 50,
                    child: ClipOval(child: CircularProgressIndicator()),
                  )
                : CircleAvatar(
                    radius: 50,
                    child: ClipOval(
                      child: Image.memory(
                        base64Decode(profileImage),
                        width: 100,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
