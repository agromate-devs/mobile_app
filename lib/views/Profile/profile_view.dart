import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/utils.dart';
import 'package:agromate/views/Profile/profile_view_model.dart';
import 'package:agromate/views/Profile/widgets/logout_button.dart';
import 'package:agromate/widgets/agromate_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'widgets/profile_actions_section.dart';
import 'widgets/profile_image_widget.dart';

class ProfileView extends StatelessWidget {
  final FlutterSecureStorage secureStorage =
      GetIt.instance<FlutterSecureStorage>();

  ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: checkLogin(secureStorage, context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final jwt = getJWT();
        final profilePageViewModel = ProfileViewModel(parseJwt(jwt!));

        return Scaffold(
          body: Column(
            children: [
              AgromateAppBar(
                title: "Welcome to your dashboard!",
                subTitle: "Manage your account and settings here",
                child: Container(),
              ),
              RefreshIndicator(
                onRefresh: () {
                  debugPrint("Refreshing plants...");
                  return profilePageViewModel.refreshProfile(context);
                },
                child: ListView(
                  shrinkWrap: true,
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Observer(
                      builder: (_) {
                        return ProfileImageWidget(
                          profileImage: profilePageViewModel.profileImage,
                          // Changing the image updates the user
                          onTap: hasPermission(Permission.userUpdate)
                              ? () => profilePageViewModel.changeProfileImage(
                                  context,
                                )
                              : () {},
                        );
                      },
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          profilePageViewModel.username,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    ProfileActionsSection(
                      onSettingsTap: () =>
                          profilePageViewModel.goToAccountSettings(context),
                      onHelpTap: profilePageViewModel.openDocs,
                    ),
                    TextButton(
                      onPressed: profilePageViewModel.openRepo,
                      child: const Text("Made with ❤️ by Andreock"),
                    ),
                    TextButton(
                      onPressed: profilePageViewModel.openChangeLog,
                      child: const Text("Version 0.0.2"),
                    ),
                    LogOutButton(
                      onLogout: () async {
                        await profilePageViewModel.logout(context);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
