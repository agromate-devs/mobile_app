import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';

import '../../models/Plant.dart';
import '../../utils.dart';

part 'wishlist_change_notifier.dart';
part 'wishlist_model.g.dart';

class WishlistModel = _WishlistModel with _$WishlistModel;

abstract class _WishlistModel with Store {
  _WishlistModel() {
    // Receive the plants added from the other pages
    if (GetIt.instance.isRegistered<WishlistChangeNotifier>()) {
      GetIt.instance<WishlistChangeNotifier>()._wishlistModel = this;
    }
  }

  @observable
  var _plants = List<Plant>.empty(growable: true);

  @observable
  String _searchQuery = "";

  // Needed by the view to choose the empty-state message
  String get searchQuery => _searchQuery;

  // Plants to show, filtered by the current search query
  @computed
  List<Plant> get filteredPlants =>
      filterByQuery(_plants, _searchQuery, (plant) => plant.name).toList();

  @action
  void setPlants(List<Plant> newPlants) {
    _plants = newPlants;
  }

  // Private: only WishlistAdditionModel adds plants
  @action
  void _addPlant(Plant plant) {
    if (_plants.any((p) => p.id == plant.id)) return;
    _plants = [..._plants, plant];
  }

  @action
  void removePlant(Plant plant) {
    // New list reference to trigger MobX reactivity
    _plants = _plants.where((p) => p.id != plant.id).toList();
  }

  @action
  void setSearchQuery(String query) {
    _searchQuery = query;
  }
}
