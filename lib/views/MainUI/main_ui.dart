import 'package:agromate/utils.dart';
import 'package:agromate/widgets/no_connection_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import 'main_ui_view_model.dart';

class MainUI extends StatefulWidget {
  final MainUIPage? initialIndex;

  const MainUI({super.key, this.initialIndex});

  @override
  State<MainUI> createState() => _MainUIState();
}

class _MainUIState extends State<MainUI> {
  // Owned by the state so that rebuilding MainUI doesn't recreate the pages
  // or start the FCM registration again
  late final Future<void> _fcmRegistration;
  late final MainUIViewModel _mainUIViewModel;

  @override
  void initState() {
    super.initState();
    _mainUIViewModel = MainUIViewModel(
      initialIndex: widget.initialIndex?.index,
    );
    _fcmRegistration = listenFcmRegistration(
      context,
    ); // This handle the return to login page
  }

  void _onTabSelected(int index) {
    _mainUIViewModel.setCurrentIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        if (_mainUIViewModel.isCheckingConnection) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!_mainUIViewModel.isConnected!) {
          return NoConnectionView(
            onRetry: _mainUIViewModel.checkConnectivity,
            icon: Icons.wifi_off_rounded,
            title: 'No internet connection',
            message: 'Check your connection and try again.',
          );
        }
        if (_mainUIViewModel.isServerReachable == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!_mainUIViewModel.isServerReachable!) {
          return NoConnectionView(
            onRetry: _mainUIViewModel.checkConnectivity,
            icon: Icons.cloud_off_rounded,
            title: 'Server unreachable',
            message:
                'The server is not responding right now. Please try again later.',
          );
        }

        return FutureBuilder(
          future: _fcmRegistration,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            return Scaffold(
              body: Observer(
                builder: (_) => IndexedStack(
                  index: _mainUIViewModel.currentIndex,
                  sizing: StackFit.expand,
                  children: _mainUIViewModel.pages,
                ),
              ),
              bottomNavigationBar: Observer(
                builder: (_) => BottomNavigationBar(
                  type: BottomNavigationBarType.fixed,
                  items: <BottomNavigationBarItem>[
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.videocam_rounded),
                      label: 'Webcam',
                    ),
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.search),
                      label: 'Search',
                    ),
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.favorite),
                      label: 'Favorite',
                    ),
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.person),
                      label: 'Profile',
                    ),
                    if (_mainUIViewModel.isAdmin)
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.admin_panel_settings),
                        label: 'Admin',
                      ),
                  ],
                  currentIndex: _mainUIViewModel.currentIndex,
                  onTap: _onTabSelected,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
