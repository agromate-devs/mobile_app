import 'package:flutter/material.dart';

import '../../utils.dart';
import 'agrosmart_system_info_model.dart';
import 'agrosmart_system_info_repository.dart';

class AgrosmartSystemInfoViewModel {
  late final AgrosmartSystemInfoRepository _repository;
  late AgrosmartSystemInfoModel _systemInfo;

  static Future<AgrosmartSystemInfoViewModel?> getInstance(
    BuildContext context,
    String macAddress,
  ) async {
    AgrosmartSystemInfoViewModel instance = AgrosmartSystemInfoViewModel();
    instance._repository = AgrosmartSystemInfoRepository(
      macAddress: macAddress,
    );

    final res = await instance._repository.getSystemInfo();
    if (res == null) {
      if (!context.mounted) {
        throw Exception("Context is not mounted. It shouldn't happen");
      }

      showAlert(
        context,
        title: "Error during getting System Info",
        message:
            "An error occurred while getting Agrosmart information. Please try again.",
        onProceed: () {
          Navigator.of(context).pop();
        },
      );
      return null;
    }

    instance._systemInfo = res;

    return instance;
  }

  // --- Firmware getters ---
  String get firmwareHash => _systemInfo.firmwareHash;

  String get idfVersion => _systemInfo.idfVersion;

  String get compileDate => _systemInfo.compileDate;

  String get compileTime => _systemInfo.compileTime;

  // --- Hardware getters ---
  String get cpuFrequency => '${_systemInfo.cpuFreqMhz} MHz';

  String get freeHeap => _formatBytes(_systemInfo.freeHeapBytes);

  String get freeInternalHeap =>
      _formatBytes(_systemInfo.freeInternalHeapBytes);

  // --- Wi-Fi getters ---
  String get wifiSsid => _systemInfo.wifiSsid;

  String get wifiIp => _systemInfo.wifiIp;

  String get wifiRssi => '${_systemInfo.wifiRssi} dBm';

  // --- Security getters ---
  String get flashEncryptionText =>
      _systemInfo.flashEncryption ? 'Enabled' : 'Disabled';

  bool get flashEncryption => _systemInfo.flashEncryption;

  String get secureBootText => _systemInfo.secureBoot ? 'Enabled' : 'Disabled';

  bool get secureBoot => _systemInfo.secureBoot;

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> updateAgrosmart(BuildContext context) async {
    await showAlert(
      context,
      title: "Update Agrosmart",
      message: "Are you sure you want to update this Agrosmart?",
      confirmText: "Yes",
      cancelText: "No",
      onProceed: () async {
        final success = await _repository.updateAgrosmart();
        if (!context.mounted) return;

        if (success) {
          await showAlert(
            context,
            title: "Update",
            message: "Update command sent successfully!",
          );
        } else {
          await showAlert(
            context,
            title: "Update Failed",
            message: "Failed to send update command. Please try again.",
          );
        }
      },
      onCancel: () {},
    );
  }

  Future<void> rebootAgrosmart(BuildContext context) async {
    await showAlert(
      context,
      title: "Reboot Agrosmart",
      message: "Are you sure you want to reboot this Agrosmart?",
      confirmText: "Yes",
      cancelText: "No",
      onProceed: () async {
        final success = await _repository.rebootAgrosmart();
        if (!context.mounted) return;

        if (success) {
          await showAlert(
            context,
            title: "Reboot",
            message: "Reboot command sent successfully!",
          );
        } else {
          await showAlert(
            context,
            title: "Reboot Failed",
            message: "Failed to send reboot command. Please try again.",
          );
        }
      },
      onCancel: () {},
    );
  }
}
