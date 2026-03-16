import 'package:get/get.dart';

import '../../models/Plant.dart';

class WishListPageModel {
  var plants = List<Plant>.empty(growable: true).obs;
  String _searchQuery = "";

  void addPlant(Plant plant) {
    plants.add(plant);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
  }

  String get searchQuery => _searchQuery;
}
