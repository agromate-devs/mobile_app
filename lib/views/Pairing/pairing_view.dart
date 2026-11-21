import 'package:agromate/models/Plant.dart';
import 'package:agromate/views/Pairing/pairing_view_model.dart';
import 'package:flutter/material.dart';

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
          onPressed: () => Navigator.of(context).pop(),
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
                  const Text(
                    'Pair a new Agrosmart',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F3A5F),
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: verticalSpacing),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        await pairingViewModel.startPairingUI(context);
                      },
                      child: const Text('Start the pairing'),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'The search requires active geolocation, a 2.4GHz wifi network, and can take a few minutes',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFB0B0B0),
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
