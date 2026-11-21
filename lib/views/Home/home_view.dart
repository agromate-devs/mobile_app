import 'dart:convert';

import 'package:agromate/utils.dart';
import 'package:agromate/views/Home/home_view_model.dart';
import 'package:agromate/views/Home/widgets/agrosmart_list.dart';
import 'package:agromate/views/Home/widgets/no_agrosmart_section.dart';
import 'package:agromate/widgets/agromate_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

class HomeView extends StatefulWidget {
  @override
  State<HomeView> createState() => HomeViewState();

  const HomeView({super.key});
}

class HomeViewState extends State<HomeView> {
  final FlutterSecureStorage secureStorage =
      GetIt.instance<FlutterSecureStorage>();
  late HomeViewModel homePageViewModel;

  @override
  void initState() {
    super.initState();
    final jwt = getJWT(); // Put JWT here to avoid unregistered error
    if (jwt != null) {
      homePageViewModel = HomeViewModel(parseJwt(jwt));
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: Check if cache is still valid
    return FutureBuilder(
      future:
          homePageViewModel
              .initialized // Don't reload page if is already loaded. Auth is checked before every request
          ? null
          : checkLogin(secureStorage, context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        return Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AgromateAppBar(
                title: "Hello ${homePageViewModel.username}",
                subTitle: "Welcome to Agromate!",
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  // Rebuilt when the image is downloaded or changed from the profile
                  child: Observer(
                    builder: (_) {
                      final image = homePageViewModel.profileImage;
                      return image.isNotEmpty
                          ? CircleAvatar(
                              radius: 30,
                              backgroundImage: MemoryImage(base64Decode(image)),
                            )
                          : const CircleAvatar(
                              radius: 30,
                              child: ClipOval(
                                child: CircularProgressIndicator(),
                              ),
                            );
                    },
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsetsGeometry.directional(top: 20, start: 20),
                child: Text(
                  "My Plants",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
              ),
              Expanded(
                child: Observer(
                  builder: (_) =>
                      homePageViewModel.homePageModel.agrosmarts.isEmpty
                      ? const NoAgrosmartSection()
                      : AgrosmartList(
                          agrosmarts:
                              homePageViewModel.homePageModel.agrosmarts,
                          onRefresh: homePageViewModel.refresh,
                          isLoading: () => homePageViewModel.isLoading,
                          getMetrics: homePageViewModel.getMetricsForAgrosmart,
                          onDeleteAgrosmart: homePageViewModel.deleteAgrosmart,
                          onAgrosmartTap: (agrosmart, context, detection) =>
                              homePageViewModel.goToAgrosmartDetail(
                                agrosmart: agrosmart,
                                context: context,
                                latestDetection: detection,
                              ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
