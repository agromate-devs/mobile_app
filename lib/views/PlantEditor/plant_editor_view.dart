import 'package:agromate/models/Plant.dart';
import 'package:agromate/widgets/agromate_button.dart';
import 'package:agromate/widgets/plant_settings/atmosphere_settings_section.dart';
import 'package:agromate/widgets/plant_settings/hydration_settings_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import './widgets/difficulty_stars.dart';
import './widgets/plant_editor_header.dart';
import './widgets/plant_info_section.dart';
import 'plant_editor_viewmodel.dart';

class PlantEditorView extends StatelessWidget {
  final viewModel = PlantEditorViewModel();
  final Plant? plantToEdit;

  PlantEditorView({super.key, required this.plantToEdit});

  final verticalSpacing = 20.0;
  final textStyle = const TextStyle(
    // Subtitle style
    fontSize: 14,
    fontWeight: FontWeight.w300,
    color: Colors.black,
  );

  Widget _buildHydrationSettings(PlantEditorViewModel viewModel) =>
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

  Widget _buildAtmosphereSettings(PlantEditorViewModel viewModel) =>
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
    final action = plantToEdit != null ? "Update" : "Add";

    return FutureBuilder(
      future: viewModel.setPlant(plantToEdit),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        return Scaffold(
          appBar: AppBar(title: const Text("Plant Editor")),
          body: ListView(
            children: [
              Observer(
                builder: (_) => PlantEditorHeader(
                  plantImage: viewModel.plantImage,
                  onUploadPhoto: () => viewModel.setPlantImage(context),
                ),
              ),
              SizedBox(height: verticalSpacing),
              Padding(
                padding: EdgeInsetsGeometry.symmetric(
                  horizontal: verticalSpacing,
                ),
                child: Form(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "PLANT INFO",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      PlantInfoSection(
                        plantName: viewModel.plantName,
                        plantDescription: viewModel.plantDescription,
                        imageCopyright: viewModel.imageCopyright,
                        onPlantNameChanged: viewModel.setPlantName,
                        onPlantDescriptionChanged:
                            viewModel.setPlantDescription,
                        onImageCopyrightChanged:
                            viewModel.setPlantImageCopyright,
                      ),
                      SizedBox(height: verticalSpacing),
                      Observer(
                        builder: (_) => _buildHydrationSettings(viewModel),
                      ),
                      SizedBox(height: verticalSpacing),
                      Observer(
                        builder: (_) => _buildAtmosphereSettings(viewModel),
                      ),
                      SizedBox(height: verticalSpacing),
                      const Text(
                        "DIFFICULTY",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Observer(
                        builder: (_) => DifficultyStars(
                          difficultyLevel: viewModel.difficultyLevel,
                          onDifficultyChanged: viewModel.setDifficultyLevel,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: verticalSpacing),
              Padding(
                padding: EdgeInsetsGeometry.symmetric(
                  horizontal: verticalSpacing,
                ),
                child: AgromateButton(
                  text: "$action plant to database",
                  icon: plantToEdit != null ? Icons.edit : Icons.add,
                  onPressed: () {
                    viewModel.addPlantToDatabase(context);
                  },
                ),
              ),
              SizedBox(height: verticalSpacing),
              Padding(
                padding: EdgeInsetsGeometry.symmetric(
                  horizontal: verticalSpacing,
                ),
                child: AgromateButton(
                  text: "Cancel",
                  icon: Icons.cancel_outlined,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  color: Colors.red,
                ),
              ),
              SizedBox(height: verticalSpacing),
            ],
          ),
        );
      },
    );
  }
}
