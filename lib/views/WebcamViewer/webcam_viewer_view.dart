import 'package:agromate/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'webcam_viewer_view_model.dart';

class WebcamViewerView extends StatefulWidget {
  final String webcamID;

  const WebcamViewerView({super.key, required this.webcamID});

  @override
  State<WebcamViewerView> createState() => _WebcamViewerViewState();
}

// State here is necessary due to bug in WebRTC library and Android
// Video won't render until state is updated
class _WebcamViewerViewState extends State<WebcamViewerView> {
  final RTCVideoRenderer _renderer = RTCVideoRenderer();
  final WebcamViewerViewModel _viewModel = WebcamViewerViewModel();
  final ValueNotifier<Future<void>?> _initFuture = ValueNotifier(null);

  // Trigger video track render on Android. Without setState video isn't rendered
  void onIceConnected() {
    debugPrint("ICE connected setState");
    setState(() {});
  }

  @override
  void initState() {
    debugPrint("WebcamViewerView initState called");
    super.initState();
    // Show password dialog after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showPasswordDialog();
    });
  }

  Future<void> _showPasswordDialog() async {
    final username = getUsername(context);
    final formKey = GlobalKey<FormState>();

    showCustomAlert(
      context,
      title: "Please enter your account password",
      content: SizedBox(
        height: 135,
        child: Form(
          key: formKey,
          autovalidateMode: AutovalidateMode.onUnfocus,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.name,
                initialValue: username,
                enabled: false,
              ),
              const SizedBox(height: 16),
              Observer(
                builder: (_) => TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: const OutlineInputBorder(),
                    suffixIcon: !_viewModel.hasPasswordInput
                        ? null
                        : IconButton(
                            iconSize: 20,
                            icon: Icon(
                              _viewModel.isPasswordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            tooltip: _viewModel.isPasswordVisible
                                ? 'Hide password'
                                : 'Show password',
                            onPressed: _viewModel.togglePasswordVisibility,
                          ),
                  ),
                  obscureText: !_viewModel.isPasswordVisible,
                  onChanged: _viewModel.setPassword,
                  validator: (value) {
                    return isValidStringValidator(value);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      canProceed: () => formKey.currentState?.validate() ?? false,
      onProceed: () {
        if (!isValidString(_viewModel.password)) return;

        _initFuture.value = _viewModel.initialize(
          widget.webcamID,
          _renderer,
          context,
          onIceConnected,
          username,
          _viewModel.password,
        );
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
        // Set preferred orientations to landscape only to show video in full screen
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      },
      onCancel: () {
        Navigator.of(context).pop();
      },
      confirmText: "Connnect to Webcam",
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _initFuture,
      builder: ((context, value, child) {
        return FutureBuilder(
          future: value,
          builder: (context, snapshot) {
            if (value == null ||
                snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                appBar: AppBar(title: const Text('Webcam Viewer')),
                body: const Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.connectionState == ConnectionState.done) {
              return PopScope(
                canPop: true,
                onPopInvokedWithResult: (didPop, result) async {
                  debugPrint(
                    "onPopInvokedWithResult: didPop=$didPop, result=$result",
                  );
                  await _viewModel.dispose();
                },
                child: Scaffold(
                  appBar: AppBar(title: const Text('Webcam Viewer')),
                  body: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: RTCVideoView(
                        _renderer,
                        filterQuality: FilterQuality.high,
                        placeholderBuilder: (context) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            } else {
              return Scaffold(
                appBar: AppBar(title: const Text('Webcam Viewer')),
                body: const Center(child: CircularProgressIndicator()),
              );
            }
          },
        );
      }),
    );
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    // Restore default orientations
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }
}
