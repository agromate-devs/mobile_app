import 'package:agromate/views/PlantEditor/plant_editor_view.dart';
import 'package:agromate/views/Search/search_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../models/Plant.dart';
import '../../utils.dart';
import 'search_repository.dart';

class SearchViewModel {
  final SearchPageModel _searchPageModel = SearchPageModel();
  final SearchRepository _searchBaseRepository = SearchRepository();
  bool initialized = false;

  List<Plant> get plants => _searchPageModel.filteredPlants;

  void onSearchChanged(String query) {
    _searchPageModel.setSearchQuery(query);
  }

  Future<void> loadPlants() async {
    debugPrint("LoadPLants");
    final plantsData = await _searchBaseRepository.getPlants();
    if (plantsData == null) {
      return;
    }
    _searchPageModel.setPlants(plantsData);
  }

  Future<bool> checkAndFetch(
    BuildContext context,
    FlutterSecureStorage secureStorage,
  ) async {
    if (!context.mounted) return false;
    if (initialized) return true;

    debugPrint("Mounted");
    if (await checkLogin(secureStorage, context) == false) {
      debugPrint("checkLoginFalse");
      return false;
    }
    debugPrint("Nothing");
    await loadPlants();
    initialized = true;
    return true;
  }

  void goToPlantEditor(BuildContext context) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PlantEditorView(plantToEdit: null),
      ),
    );

    if (result == null) {
      return;
    }

    debugPrint("Returned from PlantEditorView with result: $result");
    if (result) {
      await loadPlants();
    }
  }

  Future<void> toPlantDetail(Plant item, BuildContext context) async {
    final result = await goToPlantDetail(item, context);
    debugPrint("Returned from PlantEditorView with result: $result");
    if (result == true) {
      await loadPlants();
    }
  }

  void removePlant(Plant item, BuildContext context) async {
    final result = await _searchBaseRepository.deletePlant(item.id);
    if (!context.mounted) return;
    if (!result) {
      await showAlert(
        context,
        title: 'Error',
        message:
            "Failed to remove plant. Please make sure it's not referenced by any agrosmart and try again.",
      );
    }
  }
}
