import 'dart:convert';

import 'package:agromate_mobile_app/views/SearchPage/SearchPageModel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/Plant.dart';
import '../../utils.dart';
import '../../widgets/PlantDetailPage.dart';

class PlantsProvider extends GetConnect {
  final SharedPreferencesAsync prefs;

  PlantsProvider({required this.prefs});

  Future<List<Plant>?> getPlants() async {
    final apiUrl = dotenv.env['API_URL'];
    final jwtToken = await prefs.getString("authToken");

    if (jwtToken == null) {
      throw Exception("JWT token is not found in SharedPreferences");
    }

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final response = await get(
      '$apiUrl/plants',
      headers: {"Authorization": "Bearer $jwtToken"},
    );
    print("Response status: ${response.statusCode}");
    if (!response.isOk || response.bodyString == null) {
      print("Network error: ${response.statusCode} - ${response.statusText}");
      return null;
    }
    final body = jsonDecode(response.bodyString!);
    print("Response body: $body");
    return (body["data"] as List).map((e) => Plant.fromJson(e)).toList();
  }
}

class SearchPageViewModel {
  final SearchPageModel _searchPageModel = SearchPageModel();
  late PlantsProvider _plantsProvider;

  SearchPageViewModel(SharedPreferencesAsync prefs) {
    _plantsProvider = PlantsProvider(prefs: prefs);
  }

  Future<void> loadPlants() async {
    final plantsData = await _plantsProvider.getPlants();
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
