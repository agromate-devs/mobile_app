import 'dart:typed_data';

import 'package:get_it/get_it.dart';

import '../utils/plant_image_repository.dart';
import '../views/Home/home_repository.dart';
import 'app_cache.dart';
import 'owned_agrosmart.dart';

/// Plant images by name.
typedef PlantImageCache = AppCache<String, Uint8List>;

/// Latest metrics of each agrosmart by mac address.
typedef AgrosmartMetricsCache = AppCache<String, Object>;

/// Agrosmarts of the user, stored under [agrosmartsCacheKey].
typedef AgrosmartsCache = AppCache<String, List<OwnedAgrosmart>>;

/// The agrosmarts are fetched all together, so they're a single cache entry.
const agrosmartsCacheKey = 'agrosmarts';

void registerAppCaches() {
  final getIt = GetIt.instance;
  final homeRepository = HomeRepository();
  getIt.registerSingleton<PlantImageCache>(
    PlantImageCache(
      ttl: const Duration(hours: 24),
      fetch: PlantImageRepository.fetchImageWithAuth,
    ),
  );
  getIt.registerSingleton<AgrosmartMetricsCache>(
    AgrosmartMetricsCache(
      ttl: const Duration(minutes: 5),
      fetch: homeRepository.getAgrosmarMetrics,
    ),
  );
  getIt.registerSingleton<AgrosmartsCache>(
    AgrosmartsCache(
      ttl: const Duration(minutes: 15),
      fetch: (_) => homeRepository.getAgrosmarts(),
    ),
  );
}

/// Replaces every cache with an empty one, when the user logs out.
///
/// A request still in progress can only store its result in the old instance,
/// so the next user can't receive the data of the previous one.
void resetAppCaches() {
  final getIt = GetIt.instance;
  getIt.unregister<PlantImageCache>();
  getIt.unregister<AgrosmartMetricsCache>();
  getIt.unregister<AgrosmartsCache>();
  registerAppCaches();
}
