import 'package:agromate/views/PlantDetail/plant_detail_view.dart';
import 'package:flutter/material.dart';

import 'models/Plant.dart';

// More specific utils
export 'utils/dialog_utils.dart';
export 'utils/firebase/fcm_installation_utils.dart';
export 'utils/login_utils.dart';
export 'utils/plant_image_repository.dart';
export 'models/profile_image/profile_image_utils.dart';
export 'models/user_permissions/user_permissions_utils.dart';
export 'utils/time_utils.dart';
export 'utils/validation_utils.dart';

// General utils that can be used across the app

Future<dynamic> goToPlantDetail(Plant plant, BuildContext context) async {
  return Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (context) => PlantDetail(plant: plant)));
}

// Generic filter that matches items whose searchable field contains the query
// (case-insensitive). Returns the original list when the query is empty.
List<T> filterByQuery<T>(
  List<T> items,
  String query,
  String Function(T item) searchFieldGetter,
) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) {
    return items;
  }
  return items
      .where(
        (item) =>
            searchFieldGetter(item).toLowerCase().contains(normalizedQuery),
      )
      .toList();
}
