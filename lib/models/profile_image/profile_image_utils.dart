import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../user_permissions/user_permissions.dart';
import '../user_permissions/user_permissions_utils.dart';
import 'profile_image.dart';
import '../../views/Profile/profile_repository.dart';

// Save the image in the shared model, using the default one when the user
// doesn't have an image
Future<void> setProfileImage(String? image) async {
  GetIt.instance<ProfileImage>().setImage(
    image == null || image.isEmpty ? await _loadDefaultImage() : image,
  );
}

// Download the latest profile image from the backend. Without the permission
// to read the user the default image is used
Future<void> fetchProfileImage() async {
  if (!hasPermission(Permission.userRead)) {
    await setProfileImage(null);
    return;
  }

  try {
    final profile = await ProfileRepository().refreshProfile();
    if (profile == null) return;
    await setProfileImage(profile.profileImage);
  } catch (e) {
    debugPrint("Error fetching profile image: $e");
  }
}

Future<String> _loadDefaultImage() async {
  final bytes = await rootBundle.load("assets/images/empty_profile_image.png");
  return base64Encode(bytes.buffer.asUint8List());
}
