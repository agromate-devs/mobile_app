import 'package:agromate_mobile_app/views/SearchPage/SearchPageModel.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/Plant.dart';
import '../../utils.dart';
import '../PlantDetailPage/PlantDetailPageView.dart';
import 'SearchPageProvider.dart';

class SearchPageViewModel {
  final SearchPageModel _searchPageModel = SearchPageModel();
  late SearchPageProvider _searchPageProvider;

  SearchPageViewModel(SharedPreferencesAsync prefs) {
    _searchPageProvider = SearchPageProvider(prefs: prefs);
  }

  Future<void> loadPlants() async {
    final plantsData = await _searchPageProvider.getPlants();
    if (plantsData == null) {
      return;
    }
    _searchPageModel.plants.value = plantsData;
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

  List<Plant> get plants => _searchPageModel.plants.value;

  void goToPlantDetail(Plant plant) {
    Get.to(() => PlantDetailPage(plant: plant));
  }
}
