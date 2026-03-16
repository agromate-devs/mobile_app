import 'package:agromate_mobile_app/widgets/PlantCard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/AgromateAppBar.dart';
import 'wishListPageViewModel.dart';

class WishListPageView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final SharedPreferencesAsync prefs = Get.find();
    final wishListPageViewModel = WishListPageViewModel(prefs);

    return FutureBuilder(
      future: wishListPageViewModel.checkAndFetch(prefs),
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
                title: "Search for your favorite plants!",
                subTitle: "Find the plants you love!",
                searchBar: true,
                children: SizedBox.shrink(),
              ),
              Expanded(
                child: Obx(() {
                  if (wishListPageViewModel.plants.isEmpty) {
                    return Center(
                      child: Text(
                        "Wishlist is empty. Go to the search page to add your favorite plants here!",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  } else {
                    return ListView.builder(
                      itemCount: wishListPageViewModel.plants.length,
                      itemBuilder: (context, index) {
                        final item = wishListPageViewModel.plants[index];
                        return Dismissible(
                          key: ValueKey(item.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (direction) {
                            wishListPageViewModel.removePlant(item);
                          },
                          child: InkWell(
                            onTap: () {
                              wishListPageViewModel.goToPlantDetail(item);
                            },
                            child: PlantSearchCard(plant: item),
                          ),
                        );
                      },
                    );
                  }
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}
