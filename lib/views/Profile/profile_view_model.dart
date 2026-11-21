import 'dart:convert';

import 'package:agromate/utils.dart';
import 'package:agromate/views/Settings/settings_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/profile_image/profile_image.dart';
import 'profile_model.dart';
import 'profile_repository.dart';

const int _imageSizeLimit = 2000000; // 2MB - in bytes
final String _imageSizeLimitStr = (_imageSizeLimit / 1000000).toStringAsFixed(
  1,
); // 2.0MB - in MB

class ProfileViewModel {
  final FlutterSecureStorage secureStorage =
      GetIt.instance<FlutterSecureStorage>();
  late Map<String, dynamic> jwt;
  final profilePageModel = ProfilePageModel();
  final profileBaseRepository = ProfileRepository();
  final ProfileImage _profileImageModel = GetIt.instance<ProfileImage>();

  ProfileViewModel(Map<String, dynamic> token) {
    jwt = token;
    profilePageModel.setUsername(jwt['username']);
  }

  Future<void> logout(BuildContext context) async {
    // Remove FID in case this app is going to be used by another user
    if (await deleteFcmInstallation(sendRequest: true)) {
      if (await profileBaseRepository.logout()) {
        if (!context.mounted) return;
        await logoutFromAccount(context, secureStorage, deleteFCM: false);
        return;
      }
    }

    // If the code arrive here, there was a problem in the requests
    if (!context.mounted) return;
    await showAlert(
      context,
      title: "Error",
      message: "Failed to log out. Please try again.",
    );
    return;
  }

  String get username => profilePageModel.username;

  String get profileImage => _profileImageModel.image;

  Future<void> openRepo() async {
    final Uri url = Uri.parse('https://github.com/agromate-devs/mobile_app');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> openChangeLog() async {
    final Uri url = Uri.parse(
      'https://github.com/agromate-devs/mobile_app/releases',
    );
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> openDocs() async {
    final Uri url = Uri.parse('https://agromate-devs.github.io/website/docs');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> changeProfileImage(BuildContext context) async {
    XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return;

    if (!context.mounted) return;
    CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: image.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      maxHeight: 256,
      maxWidth: 256,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 70,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Set a profile picture',
          toolbarColor: const Color(0xFF5CBB9A),
          toolbarWidgetColor: Colors.white,
          aspectRatioPresets: [CropAspectRatioPreset.square],
        ),
        IOSUiSettings(
          title: 'Set a profile picture',
          aspectRatioPresets: [CropAspectRatioPreset.square],
        ),
        WebUiSettings(context: context),
      ],
    );

    if (croppedFile == null) return;
    final bytes = await croppedFile.readAsBytes();

    if (bytes.length > _imageSizeLimit) {
      if (!context.mounted) return;
      await showAlert(
        context,
        title: "Image too large",
        message: "Please select an image smaller than ${_imageSizeLimitStr}MB.",
      );
      return;
    }

    final encodedImage = base64Encode(bytes);
    if (!(await profileBaseRepository.updateProfileImage(encodedImage))) {
      if (!context.mounted) return;
      await showAlert(
        context,
        title: "Error",
        message: "Failed to update profile image. Please try again.",
      );
      return;
    }
    await setProfileImage(encodedImage);
  }

  Future<void> refreshProfile(BuildContext context) async {
    debugPrint("Refreshing profile...");
    final profile = await profileBaseRepository.refreshProfile();
    if (profile == null) {
      if (!context.mounted) return;
      showAlert(context, title: "Error", message: "Can't update user profile");
      return;
    }

    if (profile.username != profilePageModel.username) {
      if (!context.mounted) return;
      // JWT must be updated in order to save new username
      // JWT can't be changed from client since is signed by server
      showAlert(
        context,
        title: "Username changed",
        message: "Your username has been changed. Please log in again.",
        onProceed: () async {
          await logout(context);
        },
      );
      return;
    }

    await setProfileImage(profile.profileImage);
  }

  void goToAccountSettings(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => SettingsView()));
  }
}
