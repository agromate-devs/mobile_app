import 'package:agromate_mobile_app/models/Plant.dart';
import 'package:agromate_mobile_app/views/PairingView/PairingViewModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PairingView extends StatelessWidget {
  static const verticalSpacing = 20.0;
  final Plant plant;
  final PairingViewModel pairingViewModel;

  PairingView({super.key, required this.plant})
    : pairingViewModel = PairingViewModel(plant: plant);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        'assets/images/pairing.png',
                        height: 250,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                  const SizedBox(height: verticalSpacing),
                  Text(
                    'Pair a new Agrosmart',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1F3A5F),
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: verticalSpacing),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => pairingViewModel.startPairingUI(),
                      child: const Text('Start the pairing'),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'The search requires active geolocation, a 2.4GHz wifi network, and can take a few minutes',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFFB0B0B0),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
