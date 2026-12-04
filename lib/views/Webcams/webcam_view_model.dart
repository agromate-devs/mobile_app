import 'package:agromate/models/webcam.dart';
import 'package:agromate/utils.dart';
import 'package:agromate/views/Webcams/webcam_model.dart';
import 'package:agromate/views/Webcams/webcam_repository.dart';
import 'package:flutter/material.dart';

class WebcamViewModel {
  WebcamModel webcamModel = WebcamModel();
  WebcamRepository webcamRepository = WebcamRepository();

  Future<void> getWebcams(BuildContext context) async {
    final result = await webcamRepository.getWebcams();

    if (result == null) {
      if (!context.mounted) return;
      await showAlert(
        context,
        title: "Error",
        message: "Failed to load webcams. Please try again.",
      );
      return;
    }

    if (result.isNotEmpty) {
      final List<Webcam> newWebcams = [];
      for (var webcamJson in result) {
        newWebcams.add(Webcam.fromJson(webcamJson));
      }
      webcamModel.setWebcams(newWebcams);
    } else {
      webcamModel.clearWebcams();
    }

    debugPrint("Webcams after fetching: ${webcamModel.webcams}");
  }

  Future<bool> _addWebcam(String id, String name, String password) async {
    final success = await webcamRepository.addWebcam(id, name, password);
    if (success) {
      webcamModel.addWebcam(Webcam(id: id, name: name));
      debugPrint("Webcam added successfully: $id - $name");
    }
    return success;
  }

  void addWebcam(BuildContext context) {
    final idController = TextEditingController();
    final nameController = TextEditingController();
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showCustomAlert(
      context,
      title: "Add Webcam",
      content: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Webcam Name",
                hintText: "Enter webcam name",
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (!isValidString(value)) {
                  return "Please enter a webcam name";
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: idController,
              decoration: const InputDecoration(
                labelText: "Webcam username",
                hintText: "cam_xxxxxxxx",
                border: OutlineInputBorder(),
              ),
              autocorrect: false,
              validator: (value) {
                if (!isValidString(value)) {
                  return "Please enter the webcam username";
                }
                if (!webcamModel.isValidWebcamId(value!.trim())) {
                  return "Invalid username";
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: passwordController,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(
                labelText: "Webcam password",
                hintText: "Enter webcam password",
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (!isValidString(value)) {
                  return "Please enter the webcam password";
                }
                return null;
              },
            ),
          ],
        ),
      ),
      canProceed: () => formKey.currentState?.validate() ?? false,
      onProceed: () async {
        final id = idController.text.trim();
        if (!webcamModel.isValidWebcamId(id)) return;

        final success = await _addWebcam(
          id,
          nameController.text.trim(),
          passwordController.text,
        );

        if (!success && context.mounted) {
          showAlert(
            context,
            title: "Failed to add webcam",
            message:
                "An error occurred while adding the webcam. Check that the username and password are correct and try again.",
          );
        }
      },
    );
  }

  /// Asks the user to confirm the deletion and, if confirmed, deletes the webcam on the server.
  /// Returns true only if the webcam has been deleted, so the tile can be dismissed.
  Future<bool> confirmWebcamDeletion(
    BuildContext context,
    Webcam webcam,
  ) async {
    var confirmed = false;

    await showCustomAlert(
      context,
      title: "Delete Webcam",
      content: Text(
        "Do you really want to delete ${webcam.name}? It will have to be added again with its username and password.",
      ),
      confirmText: "Delete",
      onProceed: () => confirmed = true,
    );

    if (!confirmed || !context.mounted) {
      return false;
    }

    final success = await webcamRepository.deleteWebcam(webcam.id);

    if (!success && context.mounted) {
      await showAlert(
        context,
        title: "Failed to delete webcam",
        message: "An error occurred while deleting the webcam.",
      );
    }

    return success;
  }

  void removeWebcam(Webcam webcam) {
    webcamModel.removeWebcam(webcam);
    debugPrint("Webcam deleted successfully: ${webcam.id} - ${webcam.name}");
  }
}
