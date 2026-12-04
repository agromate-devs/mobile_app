import 'package:agromate/models/Plant.dart';
import 'package:agromate/utils.dart';
import 'package:agromate/views/PlantCareSettings/plant_care_settings_view.dart';
import 'package:esp_smartconfig/esp_smartconfig.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'pairing_model.dart';

class PairingViewModel {
  final provisioner = Provisioner.espTouchV2();
  final pairingModel = PairingModel();
  final Plant plant;

  PairingViewModel({required this.plant});

  void _requestLocationEnabled(BuildContext context) {
    showAlert(
      context,
      title: "Location requested",
      message: "The location must be enabled in order to pair the Agrosmart",
      onProceed: () async {
        var serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          await Geolocator.openLocationSettings();
        }
        if (!context.mounted) return;
        await startPairingUI(context);
      },
    );
  }

  Future<void> startPairingUI(BuildContext context) async {
    debugPrint("Starting pairing UI");
    if (kIsWeb && !kDebugMode) {
      await showAlert(
        context,
        title: "Web not supported",
        message: "Web version does not support pairing Agrosmart devices.",
      );
      return;
    } else if (kIsWeb) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => PlantCareSettingsView(
            plant: plant,
            macAddress: "00:00:00:00:00:00",
            espPassword: "test-password",
            username: getUsername(context),
          ),
        ),
        (route) => false,
      );
      return;
    }

    if (await Permission.location.request().isGranted) {
      var serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!context.mounted) return;

        _requestLocationEnabled(context);
        return;
      }

      final info = NetworkInfo();
      final wifiName = await info.getWifiName();
      final wifiBSSID = await info.getWifiBSSID();
      if (!context.mounted) return;
      debugPrint("WiFi Name: $wifiName");

      if (wifiName != null && wifiBSSID != null) {
        final formKey = GlobalKey<FormState>();

        showCustomAlert(
          context,
          title: "Confirm WiFi",
          content: SizedBox(
            height: 135,
            child: Column(
              children: [
                Text(
                  "Please enter the password for the WiFi network: $wifiName",
                ),
                const SizedBox(height: 16),
                Form(
                  key: formKey,
                  autovalidateMode: AutovalidateMode.onUnfocus,
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                    onChanged: pairingModel.setPassword,
                    validator: (value) {
                      var result = isValidStringValidator(value);
                      if (result != null) {
                        return result;
                      } else if (value!.length < 8) {
                        return "Password must be at least 8 characters long";
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
          onCancel: () {
            if (!context.mounted) return;
            showAlert(
              context,
              title: "Cannot pair",
              message:
                  "You must give WiFi password to pair the Agrosmart device.",
            );
          },
          canProceed: () => formKey.currentState?.validate() ?? false,
          onProceed: () async {
            if (!isValidString(pairingModel.password) ||
                pairingModel.password.length < 8) {
              return;
            }
            if (kDebugMode) {
              debugPrint(
                "Starting provisioning with WiFi: $wifiName and password: ${pairingModel.password}",
              );
            }
            _showParingDialog(context);
            await _startProvisioning(wifiName, wifiBSSID, context);
          },
        );
      }
    }
  }

  Future<void> _startProvisioning(
    String wifiName,
    String wifiBSSID,
    BuildContext context,
  ) async {
    bool connected = false;
    final mqttURL = dotenv.env['MQTT_URL']!;
    final espPassword = generateRandomPassword(16);

    provisioner.listen((response) {
      final macAddress = response.bssidText.replaceAll(":", "").toUpperCase();
      debugPrint(
        "Device ${response.bssidText} connected to WiFi as $macAddress",
      );

      connected = true;
      provisioner.stop();

      if (!context.mounted) return;
      Navigator.of(context).pop(); // Close the pairing progress dialog

      showAlert(
        context,
        title: "Connected",
        message: "Agrosmart successfully paired!",
        onProceed: () async {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => PlantCareSettingsView(
                plant: plant,
                macAddress: macAddress,
                espPassword: espPassword,
                username: getUsername(context),
              ),
            ),
            (route) => false,
          );
        },
      );
    });

    debugPrint("Reserved data: $mqttURL;$espPassword");
    await provisioner.start(
      ProvisioningRequest.fromStrings(
        ssid: wifiName.replaceAll('"', ''),
        bssid: wifiBSSID,
        password: pairingModel.password,
        reservedData: "$mqttURL;$espPassword",
      ),
    );

    await Future.delayed(const Duration(seconds: 40), () {
      if (connected) return;

      provisioner.stop();

      if (!context.mounted) return;

      Navigator.of(context).pop(); // Close the pairing dialog on timeout
      if (!context.mounted) return;
      showAlert(
        context,
        title: "Pairing failed",
        message:
            "We couldn't pair your Agrosmart device. Please make sure the device is in pairing mode and try again.",
      );
    });
  }

  void _showParingDialog(BuildContext context) {
    showCustomAlert(
      context,
      title: "Pairing in progress...",
      confirmText: '',
      cancelText: 'Cancel',
      onCancel: () {
        provisioner.stop();
        Navigator.of(context).pop(); // Close the pairing progress dialog
      },
      content: const SizedBox(
        height: 95,
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Column(
              children: [
                Text(
                  textAlign: TextAlign.center,
                  "Please wait while we pair your Agrosmart device.",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
