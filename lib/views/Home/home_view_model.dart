import 'dart:async';

import 'package:agromate/models/app_caches.dart';
import 'package:agromate/models/owned_agrosmart.dart';
import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/models/profile_image/profile_image.dart';
import 'package:agromate/views/AgrosmartDetail/agrosmart_detail_repository.dart';
import 'package:agromate/views/Home/home_model.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:synchronized/synchronized.dart';

import '../../utils.dart';
import '../AgrosmartDetail/agrosmart_detail_view.dart';

class HomeViewModel {
  HomePageModel homePageModel = HomePageModel();
  late Map<String, dynamic> jwt;
  final AgrosmartDetailRepository _agrosmartRepository =
      AgrosmartDetailRepository();
  bool _initialized = false;
  int _loadingRequests = 0;

  HomeViewModel(Map<String, dynamic> token) {
    debugPrint("Initializing HomePageViewModel with token: $token");
    jwt = token;
    homePageModel.setUsername(jwt['username']);

    getAgrosmarts();
    _initialized = true;
  }

  bool get initialized => _initialized;

  // Not observable: it's read when a pull starts and changes during the build
  bool get isLoading => _loadingRequests > 0;

  Future<T> _trackLoading<T>(Future<T> Function() load) async {
    _loadingRequests++;
    try {
      return await load();
    } finally {
      _loadingRequests--;
    }
  }

  final ProfileImage _profileImageModel = GetIt.instance<ProfileImage>();

  // Observable: read it inside an Observer
  String get profileImage => _profileImageModel.image;

  final _agrosmartsCache = GetIt.instance<AgrosmartsCache>();

  Future<void> getAgrosmarts({bool forceRefresh = false}) async {
    if (forceRefresh) {
      _agrosmartsCache.invalidate(agrosmartsCacheKey);
    }

    final agrosmarts = await _trackLoading(
      () => _agrosmartsCache.get(agrosmartsCacheKey),
    );

    if (agrosmarts != null) {
      homePageModel.setAgrosmarts(agrosmarts);
    } else {
      homePageModel.clearAgrosmarts();
    }

    debugPrint("Agrosmarts after fetching: ${homePageModel.agrosmarts}");
  }

  String get username => homePageModel.username;

  final _metricsCache = GetIt.instance<AgrosmartMetricsCache>();

  // Held while the list is reloaded because an agrosmart isn't owned anymore
  final _reloadingNotOwned = Lock();

  Future<dynamic> getMetricsForAgrosmart(String macAddress) async {
    // Not requested at all: the 403 would be taken for an agrosmart not owned
    // anymore and the list would be reloaded at every rebuild
    if (!hasPermission(Permission.agrosmartMetricsRead)) return null;

    try {
      return await _trackLoading(() => _metricsCache.get(macAddress));
    } on AgrosmartNotOwnedException {
      // The list is out of date: reload it so the agrosmart disappears.
      // Only on 403: for other errors the list would be reloaded at every
      // rebuild, since failed metrics aren't cached
      _metricsCache.remove(macAddress);
      unawaited(_reloadAgrosmartsNotOwned());
      return null;
    }
  }

  // Several agrosmarts can fail together: a single reload is enough
  Future<void> _reloadAgrosmartsNotOwned() async {
    if (_reloadingNotOwned.locked) return;
    await _reloadingNotOwned.synchronized(
      () => getAgrosmarts(forceRefresh: true),
    );
  }

  // The list reads the metrics only when it's built, so it has to be rebuilt to
  // notice expired ones. Valid metrics come from the cache, without a request
  void reloadMetrics() {
    homePageModel.setAgrosmarts([...homePageModel.agrosmarts]);
  }

  // Reload the agrosmarts and their metrics, ignoring what's cached
  Future<void> refresh() async {
    // A load may have started after the pull: its result would replace the
    // invalidated data, so the refresh wouldn't get anything new
    if (isLoading) return;

    _metricsCache.invalidate();
    await getAgrosmarts(forceRefresh: true);

    // The refresh indicator stays visible until the metrics are loaded too.
    // The list shares these requests through the cache
    try {
      await Future.wait(
        homePageModel.agrosmarts.map(
          (agrosmart) => getMetricsForAgrosmart(agrosmart.macAddress),
        ),
      );
    } catch (e) {
      debugPrint("Error refreshing metrics: $e");
    }
  }

  Future<bool> deleteAgrosmart(
    OwnedAgrosmart agrosmart,
    BuildContext context,
  ) async {
    final success = await _agrosmartRepository.deleteAgrosmart(
      agrosmart.macAddress,
    );
    if (success) {
      homePageModel.setAgrosmarts(
        homePageModel.agrosmarts
            .where((item) => item.macAddress != agrosmart.macAddress)
            .toList(),
      );
      _metricsCache.remove(agrosmart.macAddress);
      _agrosmartsCache.invalidate(agrosmartsCacheKey);
    } else if (context.mounted) {
      await showAlert(
        context,
        title: 'Error',
        message: 'Failed to delete Agrosmart. Please try again.',
      );
    }
    return success;
  }

  Future<void> goToAgrosmartDetail({
    required OwnedAgrosmart agrosmart,
    required BuildContext context,
    Map<String, dynamic>? latestDetection,
  }) async {
    // True if the agrosmarts list changed (alias changed, agrosmart deleted or
    // not associated with the user anymore)
    final listChanged = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => AgrosmartDetailView(
          agrosmart: agrosmart,
          latestDetection: latestDetection,
        ),
      ),
    );
    if (listChanged == true) {
      // The detail page invalidated the cache, so it's downloaded again
      await getAgrosmarts();
    }
    // Always: metrics may have expired while the detail page was open
    reloadMetrics();
  }
}
