import 'package:agromate_mobile_app/utils.dart';
import 'package:agromate_mobile_app/views/HomePage/HomePageViewModel.dart';
import 'package:agromate_mobile_app/widgets/AgromateAppBar.dart';
import 'package:agromate_mobile_app/widgets/AgrosmartMetricsCard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePageView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    HomePageViewModel homePageViewModel = HomePageViewModel();
    final SharedPreferencesAsync prefs = Get.find();

    return FutureBuilder(
      future: prefs.getString("authToken"),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        homePageViewModel.init(parseJwt(snapshot.data!));

        return Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AgromateAppBar(
                title: "Hello ${homePageViewModel.username}",
                subTitle: "Welcome to Agromate!",
                children: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage(
                      'assets/images/empty_profile_image.png',
                    ),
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
                child: Obx(
                  () => homePageViewModel.agrosmarts.isEmpty
                      ? const Center(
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
                        )
                      : RefreshIndicator(
                          onRefresh: () {
                            debugPrint("Refreshing plants...");
                            return homePageViewModel.getAgrosmarts();
                          },
                          child: ListView.builder(
                            itemCount: homePageViewModel.agrosmarts.length,
                            itemBuilder: (context, index) {
                              final agrosmart =
                                  homePageViewModel.agrosmarts[index];
                              return FutureBuilder(
                                future: homePageViewModel
                                    .getMetricsForAgrosmart(
                                      agrosmart.macAddress,
                                    ),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return Container(
                                      padding: const EdgeInsets.all(20),
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  }

                                  Widget card;
                                  if (snapshot.hasError ||
                                      snapshot.data == null) {
                                    card = AgrosmartMetricsCard(
                                      metrics: null,
                                      plant: agrosmart.plant,
                                      id: agrosmart.macAddress,
                                    );
                                  } else {
                                    final metricsData = snapshot.data;
                                    debugPrint(
                                      "Metrics for ${agrosmart.plant.name}: $metricsData",
                                    );
                                    card = AgrosmartMetricsCard(
                                      metrics: metricsData[0],
                                      plant: agrosmart.plant,
                                      id: agrosmart.macAddress,
                                    );
                                  }

                                  return InkWell(
                                    onTap: () {
                                      homePageViewModel.goToAgrosmartDetail(
                                        agrosmart,
                                      );
                                    },
                                    child: card,
                                  );
                                },
                              );
                            },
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
