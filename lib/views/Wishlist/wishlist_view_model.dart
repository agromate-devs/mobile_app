import 'package:agromate/views/Wishlist/wishlist_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../models/Plant.dart';
import '../../utils.dart';
import 'wishlist_repository.dart';

class WishListViewModel {
  final WishlistModel _wishlistPageModel = WishlistModel();
  final WishListRepository _wishListRepository = WishListRepository();
  bool _initialized = false;

  bool get initialized => _initialized;

  String get searchQuery => _wishlistPageModel.searchQuery;

  List<Plant> get plants => _wishlistPageModel.filteredPlants;

  void onSearchChanged(String query) {
    _wishlistPageModel.setSearchQuery(query);
  }

  Future<void> loadPlants() async {
    final plantsData = await _wishListRepository.getPlants();
    if (plantsData == null) {
      return;
    }
    _wishlistPageModel.setPlants(plantsData);
  }

  // Reload the plants without going through the loading state of the page
  Future<void> refresh() async {
    try {
      await loadPlants();
    } catch (e) {
      debugPrint("Error refreshing wishlist: $e");
    }
  }

  Future<bool> checkAndFetch(
    BuildContext context,
    FlutterSecureStorage secureStorage,
  ) async {
    if (!context.mounted) return false;
    if (await checkLogin(secureStorage, context) == false) {
      return false;
    }
    await loadPlants();
    _initialized = true;
    return true;
  }

  void removePlant(Plant item, BuildContext context) async {
    bool result = await _wishListRepository.removePlant(item.id);
    if (!context.mounted) return;
    if (!result) {
      await showAlert(
        context,
        title: "Error",
        message: "Failed to remove plant from wishlist. Please try again.",
      );
      return;
    }
    _wishlistPageModel.removePlant(item);
  }
}
