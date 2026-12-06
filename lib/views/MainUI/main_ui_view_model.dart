import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/views/Search/search_view.dart';
import 'package:agromate/views/Webcams/webcam_view.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';

import '../../widgets/no_permission_view.dart';
import '../../widgets/permission_gate.dart';

import '../Admin/admin_view.dart';
import '../Home/home_view.dart';
import '../Profile/profile_view.dart';
import '../Wishlist/wishlist_view.dart';
import 'main_ui_model.dart';
import 'main_ui_repository.dart';

// The order must match the pages and the bottom navigation bar items.
// admin is the last one: it's shown only to admins, so the indexes of the
// other pages don't depend on the roles
enum MainUIPage { home, webcam, search, wishlist, profile, admin }

class MainUIViewModel {
  MainUIModel mainUIModel = MainUIModel();
  final Connectivity _connectivity = Connectivity();
  final MainUIRepository _mainUIRepository = MainUIRepository();

  // Flutter skips rebuilding of const widget.
  // Without the read permission a page isn't built at all, so it doesn't
  // send requests that the backend would reject
  late final List<Widget> _pages = <Widget>[
    _gate(Permission.agrosmartRead, const HomeView()),
    _gate(Permission.webcamRead, WebcamView()),
    _gate(Permission.plantRead, const SearchView()),
    _gate(Permission.wishlistRead, const WishListView()),
    _gate(Permission.userRead, ProfileView()),
    // Not built without the admin role, so it doesn't send requests that the
    // backend would reject
    Observer(builder: (_) => isAdmin ? _adminView : const SizedBox.shrink()),
  ];

  // Created once: the Observer above rebuilds when the roles change
  late final AdminView _adminView = AdminView();

  static Widget _gate(Permission permission, Widget page) => PermissionGate(
    permission: permission,
    fallback: const NoPermissionView(),
    child: page,
  );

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

  bool get isAdmin => GetIt.instance<UserPermissions>().isAdmin;

  // The admin page, if selected, is left when the user isn't an admin anymore
  int get currentIndex =>
      mainUIModel.currentIndex == MainUIPage.admin.index && !isAdmin
      ? MainUIPage.home.index
      : mainUIModel.currentIndex;

  bool? get isConnected => mainUIModel.isConnected;

  bool? get isServerReachable => mainUIModel.isServerReachable;

  bool get isCheckingConnection => mainUIModel.isCheckingConnection;
}
