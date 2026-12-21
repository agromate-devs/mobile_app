import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/views/Webcams/webcam_view_model.dart';
import 'package:agromate/widgets/permission_gate.dart';
import 'package:agromate/views/Webcams/widgets/webcam_list_tile.dart';
import 'package:agromate/widgets/agromate_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';

class WebcamView extends StatelessWidget {
  final WebcamViewModel _viewModel = WebcamViewModel();

  WebcamView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AgromateAppBar(
            title: "Watch Your Plants",
            subTitle: "Keep an eye on your plants",
            searchBar: false,
            child: PermissionGate(
              permission: Permission.webcamCreate,
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.white, size: 30),
                onPressed: () {
                  _viewModel.addWebcam(context);
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder(
              future: _viewModel.getWebcams(context),
              builder: (context, snapshot) => Observer(
                builder: (_) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final webcams = _viewModel.webcamModel.webcams;

                  if (webcams.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.videocam_off_outlined,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            "No webcams added yet",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Tap the + button to add your first webcam",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black38,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Read here: itemBuilder runs outside the Observer tracking
                  final canDelete = GetIt.instance<UserPermissions>().can(
                    Permission.webcamDelete,
                  );
                  final canStream = GetIt.instance<UserPermissions>().can(
                    Permission.webcamStream,
                  );

                  return RefreshIndicator(
                    onRefresh: () => _viewModel.getWebcams(context),
                    child: ListView.builder(
                      itemCount: webcams.length,
                      itemBuilder: (context, index) {
                        final webcam = webcams[index];
                        return Dismissible(
                          key: ValueKey(webcam.id),
                          direction: canDelete
                              ? DismissDirection.endToStart
                              : DismissDirection.none,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          confirmDismiss: (direction) =>
                              _viewModel.confirmWebcamDeletion(context, webcam),
                          onDismissed: (direction) {
                            _viewModel.removeWebcam(webcam);
                          },
                          child: WebcamListTile(
                            webcam: webcam,
                            canOpen: canStream,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
