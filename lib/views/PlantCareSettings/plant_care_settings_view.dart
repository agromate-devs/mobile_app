import 'package:agromate/models/Plant.dart';
import 'package:agromate/views/PlantCareSettings/widgets/plant_header.dart';
import 'package:agromate/widgets/plant_settings/atmosphere_settings_section.dart';
import 'package:agromate/widgets/plant_settings/hydration_settings_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import 'plant_care_settings_view_model.dart';

class PlantCareSettingsView extends StatelessWidget {
  final Plant plant;
  final String macAddress;

  // If empty string, the agrosmart will be modified
  final String espPassword;
  final PlantCareSettingsViewModel viewModel;

  PlantCareSettingsView({
    super.key,
    required this.plant,
    required this.macAddress,
    required this.espPassword,
    required String username,
  }) : viewModel = PlantCareSettingsViewModel(
         plant: plant,
         macAddress: macAddress,
         espPassword: espPassword,
         username: username,
       );

  Widget _buildHydrationSettings(PlantCareSettingsViewModel viewModel) =>
      HydrationSettingsSection(
        isTimeBasedIrrigationEnabled: viewModel.isTimeBasedIrrigationEnabled,
        toggleSoilThresholdIrrigation: viewModel.toggleSoilThresholdIrrigation,
        toggleTimeBasedIrrigation: viewModel.toggleTimeBasedIrrigation,
        irrigationFrequency: viewModel.irrigationFrequency,
        setIrrigationFrequency: viewModel.setIrrigationFrequency,
        waterQuantity: viewModel.waterQuantity,
        setWaterQuantity: viewModel.setWaterQuantity,
        soilMoistureThreshold: viewModel.soilMoistureThreshold,
        setSoilMoisture: viewModel.setSoilMoisture,
        targetHumidity: viewModel.targetHumidity,
        setTargetHumidity: viewModel.setTargetHumidity,
        isTimeBasedHumidificationEnabled:
            viewModel.isTimeBasedHumidificationEnabled,
        toggleHumidityThresholdHumidification:
            viewModel.toggleHumidityThresholdHumidification,
        toggleTimeBasedHumidification: viewModel.toggleTimeBasedHumidification,
        humidificationFrequency: viewModel.humidificationFrequency,
        setHumidificationFrequency: viewModel.setHumidificationFrequency,
        humidificationDuration: viewModel.humidificationDuration,
        setHumidificationDuration: viewModel.setHumidificationDuration,
      );

  Widget _buildAtmosphereSettings(PlantCareSettingsViewModel viewModel) =>
      AtmosphereSettingsSection(
        temperatureRange: viewModel.temperatureRange,
        setTemperatureRange: viewModel.setTemperatureRange,
        lightIntensity: viewModel.lightIntensity,
        setLightIntensity: viewModel.setLightIntensity,
        lightDuration: viewModel.lightDuration,
        lightStartTime: viewModel.lightStartTime,
        setLightStartTime: viewModel.setLightStartTime,
        lightEndTime: viewModel.lightEndTime,
        setLightEndTime: viewModel.setLightEndTime,
        lightColor: viewModel.lightColor,
        setLightColor: viewModel.setLightColor,
        disableLight: viewModel.disableLight,
        disableLightCallback: viewModel.setDisableLight,
      );

  @override
  Widget build(BuildContext context) {
    debugPrint("Building PlantCareSettings for plant: ${plant.name}");

    return Scaffold(
      backgroundColor: Colors.grey[50], // Faint background matching image
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => {viewModel.goBack(context)},
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlantHeader(
              plantImage: plant.image,
              plantName: plant.name,
              username: viewModel.username,
            ),
            const SizedBox(height: 24),
            Observer(builder: (_) => _buildHydrationSettings(viewModel)),
            const SizedBox(height: 24),
            Observer(builder: (_) => _buildAtmosphereSettings(viewModel)),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async => {await viewModel.applyChanges(context)},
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
}
