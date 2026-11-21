import 'package:agromate/views/Search/search_view.dart';
import 'package:agromate/views/Webcams/webcam_view.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../Home/home_view.dart';
import '../Profile/profile_view.dart';
import '../Wishlist/wishlist_view.dart';
import 'main_ui_model.dart';
import 'main_ui_repository.dart';

// The order must match the pages and the bottom navigation bar items
enum MainUIPage { home, webcam, search, wishlist, profile }

class MainUIViewModel {
  MainUIModel mainUIModel = MainUIModel();
  final Connectivity _connectivity = Connectivity();
  final MainUIRepository _mainUIRepository = MainUIRepository();

  // Flutter skips rebuilding of const widget
  late final List<Widget> _pages = <Widget>[
    const HomeView(),
    WebcamView(),
    const SearchView(),
    const WishListView(),
    ProfileView(),
  ];

  MainUIViewModel({int? initialIndex}) {
    setCurrentIndex(initialIndex ?? 0);
    checkConnectivity();
  }

  /// Checks the connection and then the server /health endpoint once,
  /// it's called again only from the retry buttons
  Future<void> checkConnectivity() async {
    mainUIModel.resetConnectionStatus();
    final results = await _connectivity.checkConnectivity();
    final connected =
        results.isNotEmpty && !results.contains(ConnectivityResult.none);
    mainUIModel.setConnected(connected);
    try {
      if (connected) {
        mainUIModel.setServerReachable(
          await _mainUIRepository.checkServerHealth(),
        );
      }
    } catch (e) {
      // Prioritize the device connectivity check
      if (mainUIModel.isConnected!) {
        mainUIModel.setServerReachable(false);
      }
    }
  }

  void setCurrentIndex(int index) {
    if (index < 0 || index >= _pages.length) {
      debugPrint("Index $index is out of bounds for pages list");
      return;
    }
    mainUIModel.setCurrentIndex(index);
  }

  List<Widget> get pages => _pages;

  int get currentIndex => mainUIModel.currentIndex;

  bool? get isConnected => mainUIModel.isConnected;

  bool? get isServerReachable => mainUIModel.isServerReachable;

  bool get isCheckingConnection => mainUIModel.isCheckingConnection;
}
