import 'dart:convert';

import 'package:agromate_mobile_app/views/Wishlist/WishListPageModel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/Plant.dart';
import '../../utils.dart';
import '../../widgets/PlantDetailPage.dart';

class WishListProvider extends GetConnect {
  final SharedPreferencesAsync prefs;

  WishListProvider({required this.prefs});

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
      '$apiUrl/wishlist',
      headers: {"Authorization": "Bearer $jwtToken"},
    );

    if (!response.isOk || response.bodyString == null) {
      print("Network error: ${response.statusCode} - ${response.statusText}");
      return null;
    }
    final body = jsonDecode(response.bodyString!);

    return (json.decode(body["message"]) as List)
        .map((e) => Plant.fromJson(e["plant"]))
        .toList();
  }

  Future<bool> removePlant(int plantId) async {
    final apiUrl = dotenv.env['API_URL'];
    final jwtToken = await prefs.getString("authToken");

    if (jwtToken == null) {
      throw Exception("JWT token is not found in SharedPreferences");
    }

    if (apiUrl == null) {
      throw Exception("API_URL is not defined in .env file");
    }

    final response = await delete(
      '$apiUrl/wishlist',
      headers: {"Authorization": "Bearer $jwtToken"},
      contentType: "text/plain", // Avoid fastify error due to empty body
      query: {"plantId": plantId.toString()},
    );

    if (!response.isOk || response.bodyString == null) {
      print("Network error: ${response.statusCode} - ${response.statusText}");
      return false;
    }

    return true;
  }
}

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
