import 'package:mobx/mobx.dart';

import '../../models/Plant.dart';
import '../../utils.dart';

part 'search_model.g.dart';

class SearchPageModel = _SearchModel with _$SearchPageModel;

abstract class _SearchModel with Store {
  @observable
  List<Plant> _plants = List<Plant>.empty(growable: true);

  @observable
  String _searchQuery = "";

  // Plants to show, filtered by the current search query
  @computed
  List<Plant> get filteredPlants =>
      filterByQuery(_plants, _searchQuery, (plant) => plant.name).toList();

  @action
  void setPlants(List<Plant> newPlants) {
    _plants = newPlants;
  }

  @action
  void setSearchQuery(String query) {
    _searchQuery = query;
  }
}
