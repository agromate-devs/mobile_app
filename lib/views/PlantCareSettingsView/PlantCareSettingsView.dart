import 'package:agromate_mobile_app/models/Plant.dart';
import 'package:agromate_mobile_app/widgets/ColorPickerSelector.dart';
import 'package:agromate_mobile_app/widgets/RangeSliderCard.dart';
import 'package:agromate_mobile_app/widgets/SliderCard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';

import 'PlantCareSettingsViewModel.dart';

class PlantCareSettingsView extends StatelessWidget {
  final Plant plant;
  final String macAddress;

  // If empty string, the agrosmart will be modified
  final String espPassword;
  final PlantCareSettingsViewModel viewModel;

  static final apiUrl = dotenv.env['API_URL'];

  PlantCareSettingsView({
    super.key,
    required this.plant,
    required this.macAddress,
    required this.espPassword,
  }) : viewModel = PlantCareSettingsViewModel(
         plant: plant,
         macAddress: macAddress,
         espPassword: espPassword,
       );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Faint background matching image
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => {viewModel.goBack()},
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPlantHeader(),
            const SizedBox(height: 24),
            const Text(
              "HYDRATION PARAMETERS",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Obx(
                    () => SwitchListTile(
                      title: const Text(
                        "Soil moisture threshold Irrigation",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A5F),
                        ),
                      ),
                      subtitle: const Text(
                        "Irrigate when soil moisture is below threshold",
                      ),
                      value:
                          !viewModel.model.isTimeBasedIrrigationEnabled.value,
                      onChanged: viewModel.toggleSoilThresholdIrrigation,
                      activeThumbColor: Colors.lightBlue,
                    ),
                  ),
                  Obx(
                    () => SwitchListTile(
                      title: const Text(
                        "Time-Based Irrigation",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A5F),
                        ),
                      ),
                      subtitle: const Text("Overrides threshold when active"),
                      value: viewModel.model.isTimeBasedIrrigationEnabled.value,
                      onChanged: viewModel.toggleTimeBasedIrrigation,
                      activeThumbColor: Colors.lightBlue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (viewModel.model.isTimeBasedIrrigationEnabled.value) {
                return Column(
                  children: [
                    SliderCard(
                      title: "Irrigation Frequency",
                      subText: "How often to irrigate",
                      icon: Icons.schedule,
                      color: Colors.lightBlue,
                      onChanged: viewModel.setIrrigationFrequency,
                      value: viewModel.model.irrigationFrequency,
                      unit: "h",
                      min: 1,
                      max: 48,
                    ),
                    const SizedBox(height: 12),
                    SliderCard(
                      title: "Irrigation Duration",
                      subText: "Duration of each irrigation session",
                      icon: Icons.timer,
                      color: Colors.lightBlue,
                      onChanged: viewModel.setIrrigationDuration,
                      value: viewModel.model.irrigationDuration,
                      unit: "min",
                      min: 1,
                      max: 60,
                    ),
                  ],
                );
              }

              return SliderCard(
                title: "Soil Moisture Threshold",
                subText: "Irrigate when soil moisture is below threshold",
                icon: Icons.water_drop,
                color: Colors.lightBlue,
                onChanged: viewModel.setSoilMoisture,
                value: viewModel.model.soilMoistureThreshold,
                unit: "%",
              );
            }),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Obx(
                () => Column(
                  children: [
                    CheckboxListTile(
                      title: const Text(
                        "Enable Daytime Irrigation",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A5F),
                        ),
                      ),
                      value: viewModel.model.enableDaytimeIrrigation.value,
                      onChanged: (val) =>
                          viewModel.toggleDaytimeIrrigation(val ?? true),
                      activeColor: Colors.lightBlue,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SliderCard(
              title: "Target Humidity",
              subText: "Optimal humidity level for the plant",
              icon: Icons.air,
              color: Colors.blue,
              onChanged: viewModel.setTargetHumidity,
              value: viewModel.model.targetHumidity,
              unit: "%",
            ),
            const SizedBox(height: 24),
            const Text(
              "ATMOSPHERE & LIGHT",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            RangeSliderCard(
              title: "Temperature Range",
              icon: Icons.thermostat,
              color: Colors.orange,
              onChanged: viewModel.setTemperatureRange,
              value: viewModel.model.temperatureRange,
              unit: "°C",
              min: 0,
              max: 50,
            ),
            const SizedBox(height: 12),
            SliderCard(
              title: "Light Intensity",
              subText: "0 = no light, 10 = full intensity",
              icon: Icons.wb_sunny,
              color: const Color.fromARGB(255, 238, 210, 12),
              onChanged: viewModel.setLightIntensity,
              value: viewModel.model.lightIntensity,
              unit: "/ 10",
              min: 0,
              max: 10,
            ),
            const SizedBox(height: 12),
            SliderCard(
              title: "Light Duration",
              subText: "Hours of light per day",
              icon: Icons.access_time,
              color: const Color.fromARGB(255, 238, 210, 12),
              onChanged: viewModel.setLightDuration,
              value: viewModel.model.lightDuration,
              unit: "h",
              min: 0,
              max: 24,
            ),
            const SizedBox(height: 12),
            ColorPickerSelector(
              selectedColor: viewModel.model.lightColor,
              onColorSelected: viewModel.setLightColor,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: viewModel.applyChanges,
                icon: const Icon(Icons.check_circle, size: 24),
                label: Text(
                  espPassword == ""
                      ? "Update"
                      : "Assign"
                            " plant to Agrosmart",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[200],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                '$apiUrl/plants/${plant.image}',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.local_florist,
                  size: 40,
                  color: Colors.grey[400],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => Text(
                    "${viewModel.username.toUpperCase()}'S AGROSMART",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[600],
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  plant.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_florist,
              color: Colors.green,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}
