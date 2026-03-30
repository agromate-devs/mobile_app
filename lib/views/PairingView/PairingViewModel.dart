import 'package:agromate_mobile_app/models/Plant.dart';
import 'package:agromate_mobile_app/utils.dart';
import 'package:agromate_mobile_app/views/PlantCareSettingsView/PlantCareSettingsView.dart';
import 'package:esp_smartconfig/esp_smartconfig.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'PairingModel.dart';

class PairingViewModel {
  final provisioner = Provisioner.espTouchV2();
  final pairingModel = PairingModel();
  final prefs = Get.find<SharedPreferencesAsync>();
  final Plant plant;

  PairingViewModel({required this.plant});

  void _requestLocationEnabled() {
    showMessageDialogCallback(
      "Location requested",
      "The location must be enabled in order to pair the Agrosmart",
      () async {
        var serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          await Geolocator.openLocationSettings();
        }
        Get.back();
        await startPairingUI();
      },
    );
  }

  Future<void> startPairingUI() async {
    print("Starting pairing UI");
    if (GetPlatform.isWeb && !kDebugMode) {
      showMessageDialog(
        "Web not supported",
        "Web version does not support pairing Agrosmart devices.",
      );
      return;
    } else if (GetPlatform.isWeb) {
      Get.offAll(
        () => PlantCareSettingsView(
          plant: plant,
          macAddress: "00:00:00:00:00:00",
          espPassword: "test-password",
        ),
      );
      return;
    }

    if (await Permission.location.request().isGranted) {
      var serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _requestLocationEnabled();
        return;
      }

      final info = NetworkInfo();
      final wifiName = await info.getWifiName();
      debugPrint("WiFi Name: $wifiName");

      if (wifiName != null) {
        Get.defaultDialog(
          title: "Confirm WiFi",
          content: Column(
            children: [
              Text("Please enter the password for the WiFi network: $wifiName"),
              const SizedBox(height: 16),
              Form(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  onChanged: pairingModel.setPassword,
                  validator: (value) {
                    var result = isValidString(value);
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
          onCancel: () {
            Get.back();
            showMessageDialog(
              "Cannot pair",
              "You must give WiFi password to pair the Agrosmart device.",
            );
          },
          onConfirm: () async {
            if (isValidString(pairingModel.password) != null ||
                pairingModel.password.length < 8) {
              return;
            }
            if (kDebugMode) {
              print(
                "Starting provisioning with WiFi: $wifiName and password: ${pairingModel.password}",
              );
            }
            Get.back();
            _showParingDialog();
            await _startProvisioning(wifiName);
          },
        );
      }
    }
  }

  Future<void> _startProvisioning(String wifiName) async {
    bool connected = false;
    final mqttURL = dotenv.env['MQTT_URL']!;
    final espPassword = generateRandomPassword(16);

    provisioner.listen((response) {
      final macAddress = response.bssidText.replaceAll(":", "").toUpperCase();
      debugPrint(
        "Device ${response.bssidText} connected to WiFi as ${macAddress}",
      );

      connected = true;
      provisioner.stop();
      Get.back();
      showMessageDialogCallback(
        "Connected",
        "Agrosmart successfully paired!",
        () async {
          Get.back();
          Get.offAll(
            () => PlantCareSettingsView(
              plant: plant,
              macAddress: macAddress,
              espPassword: espPassword,
            ),
          );
        },
      );
    });

    await provisioner.start(
      ProvisioningRequest.fromStrings(
        ssid: wifiName.replaceAll('"', ''),
        password: pairingModel.password,
        reservedData: "$mqttURL;$espPassword",
      ),
    );

    await Future.delayed(const Duration(seconds: 40), () {
      if (connected) return;

      provisioner.stop();
      Get.back();
      showMessageDialogCallback(
        "Pairing failed",
        "We couldn't pair your Agrosmart device. Please make sure the device is in pairing mode and try again.",
        () {
          Get.back();
        },
      );
    });
  }

  void _showParingDialog() {
    Get.defaultDialog(
      title: "Pairing in progress...",
      content: Column(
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
    );
  }
}
