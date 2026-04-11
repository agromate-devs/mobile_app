import 'package:agromate_mobile_app/views/Wishlist/WishListPageModel.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/Plant.dart';
import '../../utils.dart';
import '../PlantDetailPage/PlantDetailPageView.dart';
import 'WishListProvider.dart';

class WishListPageViewModel {
  final WishListPageModel _wishListPageModel = WishListPageModel();
  late WishListProvider _wishListProvider;

  WishListPageViewModel(SharedPreferencesAsync prefs) {
    _wishListProvider = WishListProvider(prefs: prefs);
  }

  Future<void> loadPlants() async {
    final plantsData = await _wishListProvider.getPlants();
    if (plantsData == null) {
      return;
    }
    _wishListPageModel.plants.value = plantsData;
  }

  Future<bool> checkAndFetch(SharedPreferencesAsync prefs) async {
    final token = await prefs.getString("authToken");
    if (token == null) {
      return false;
    }
    if (await checkLogin(prefs) == false) {
      return false;
    }
    await loadPlants();
    return true;
  }

  List<Plant> get plants => _wishListPageModel.plants.value;

  void goToPlantDetail(Plant plant) {
    Get.to(() => PlantDetailPage(plant: plant));
  }

  void removePlant(Plant item) async {
    bool result = await _wishListProvider.removePlant(item.id);
    if (!result) {
      showMessageDialog(
        "Error",
        "Failed to remove plant from wishlist. Please try again.",
      );
      return;
    }
    _wishListPageModel.plants.remove(item);
  }
}
