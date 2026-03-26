import 'package:agromate_mobile_app/widgets/PlantCard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/AgromateAppBar.dart';
import 'SearchPageViewModel.dart';

class SearchPageView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final SharedPreferencesAsync prefs = Get.find();
    final searchPageViewModel = SearchPageViewModel(prefs);

    return FutureBuilder(
      future: searchPageViewModel.checkAndFetch(prefs),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.data == false) {
          return Scaffold(
            body: Center(child: Text("Please login to continue.")),
          );
        }

        return Scaffold(
          body: Column(
            children: [
              AgromateAppBar(
                title: "Search new plants to plant!",
                subTitle: "The adventure begins here.",
                searchBar: true,
                children: SizedBox.shrink(),
              ),
              Expanded(
                child: Obx(
                  () => ListView.builder(
                    itemCount: searchPageViewModel.plants.length,
                    itemBuilder: (context, index) {
                      final item = searchPageViewModel.plants[index];
                      return InkWell(
                        onTap: () {
                          searchPageViewModel.goToPlantDetail(item);
                        },
                        child: PlantSearchCard(plant: item),
                      );
                    },
                  ),
                ),
              ),
              Expanded(child: Container()),
              ElevatedButton(
                onPressed: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: Colors.white),
                    Text("Add a new plant to this section"),
                  ],
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
