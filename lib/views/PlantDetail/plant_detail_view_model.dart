import 'package:agromate/views/Pairing/pairing_view.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/Plant.dart';
import '../../utils.dart';
import '../PlantEditor/plant_editor_view.dart';
import '../Wishlist/wishlist_model.dart';
import 'plant_detail_model.dart';
import 'plant_detail_repository.dart';

class PlantDetailViewModel {
  final PlantDetailModel model;
  final PlantDetailRepository _repository = PlantDetailRepository();

  PlantDetailViewModel({required Plant plant})
    : model = PlantDetailModel(plant: plant);

  Plant get plant => model.plant;

  Future<void> addToWishlist(BuildContext context) async {
    final result = await _repository.addToWishlist(plant.id);
    if (!context.mounted) return;
    if (result == null) {
      await showAlert(
        context,
        title: 'Error',
        message: 'Failed to add plant to wishlist. Please try again.',
      );
      return;
    }

    if (result == 409) {
      await showAlert(
        context,
        title: 'Failed',
        message: 'Plant already in wishlist.',
      );
    } else if (result == 200) {
      GetIt.instance<WishlistChangeNotifier>().addPlant(plant);
      await showAlert(
        context,
        title: 'Success',
        message: 'Plant added to wishlist successfully.',
      );
    } else {
      await showAlert(
        context,
        title: 'Error',
        message: 'Failed to add plant to wishlist. Please try again.',
      );
    }
  }

  bool get hasDocs => model.plantHasDocs;

  Future<void> openDocs(BuildContext context) async {
    final url = plant.docsUrl;
    if (url != null && await launchUrl(url)) return;
    if (!context.mounted) return;
    await showAlert(
      context,
      title: 'Error',
      message: 'Unable to open the plant documentation.',
    );
  }

  void goToPairing(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => PairingView(plant: plant)));
  }

  void goToPlantEditor(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PlantEditorView(plantToEdit: plant),
      ),
    );
    if (!context.mounted) return;
    Navigator.of(context).pop(true);
  }
}
