import 'package:agromate_mobile_app/views/PairingView/PairingView.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/Plant.dart';
import '../../utils.dart';
import 'PlantDetailPageModel.dart';
import 'PlantDetailPageProvider.dart';

class PlantDetailPageViewModel {
  final PlantDetailPageModel model;
  final PlantDetailPageProvider _provider;

  PlantDetailPageViewModel({
    required Plant plant,
    required SharedPreferencesAsync prefs,
  }) : model = PlantDetailPageModel(plant: plant),
       _provider = PlantDetailPageProvider(prefs: prefs);

  Plant get plant => model.plant;

  Future<void> addToWishlist() async {
    try {
      final result = await _provider.addToWishlist(plant.id);
      if (result == null) {
        showMessageDialog(
          'Error',
          'Failed to add plant to wishlist. Please try again.',
        );
        return;
      }

      if (result == 409) {
        showMessageDialog('Failed', 'Plant already in wishlist.');
      } else if (result == 200) {
        showMessageDialog('Success', 'Plant added to wishlist successfully.');
      } else {
        showMessageDialog(
          'Error',
          'Failed to add plant to wishlist. Please try again.',
        );
      }
    } catch (_) {
      showMessageDialog(
        'Authentication Error',
        'Please login to add plants to your wishlist.',
      );
    }
  }

  void goToPairing() {
    Get.to(() => PairingView(plant: plant));
  }
}
