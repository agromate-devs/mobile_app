import 'package:agromate/widgets/plant_settings/slider_card.dart';
import 'package:flutter/material.dart';

class HydrationSettingsSection extends StatelessWidget {
  final bool isTimeBasedIrrigationEnabled;
  final Function(bool) toggleSoilThresholdIrrigation;
  final Function(bool) toggleTimeBasedIrrigation;
  final int irrigationFrequency;
  final Function(int) setIrrigationFrequency;
  final int waterQuantity;
  final Function(int) setWaterQuantity;
  final int? soilMoistureThreshold;
  final Function(int) setSoilMoisture;
  final int targetHumidity;
  final Function(int) setTargetHumidity;
  final bool isTimeBasedHumidificationEnabled;
  final Function(bool) toggleHumidityThresholdHumidification;
  final Function(bool) toggleTimeBasedHumidification;
  final int humidificationFrequency;
  final Function(int) setHumidificationFrequency;
  final int humidificationDuration;
  final Function(int) setHumidificationDuration;

  const HydrationSettingsSection({
    super.key,
    required this.isTimeBasedIrrigationEnabled,
    required this.toggleSoilThresholdIrrigation,
    required this.toggleTimeBasedIrrigation,
    required this.irrigationFrequency,
    required this.setIrrigationFrequency,
    required this.waterQuantity,
    required this.setWaterQuantity,
    required this.soilMoistureThreshold,
    required this.setSoilMoisture,
    required this.targetHumidity,
    required this.setTargetHumidity,
    required this.isTimeBasedHumidificationEnabled,
    required this.toggleHumidityThresholdHumidification,
    required this.toggleTimeBasedHumidification,
    required this.humidificationFrequency,
    required this.setHumidificationFrequency,
    required this.humidificationDuration,
    required this.setHumidificationDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
          child: Material(
            color: Colors.transparent,
            child: Column(
              children: [
                SwitchListTile(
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
                  value: !isTimeBasedIrrigationEnabled,
                  onChanged: toggleSoilThresholdIrrigation,
                  activeThumbColor: Colors.lightBlue,
                ),
                SwitchListTile(
                  title: const Text(
                    "Time-Based Irrigation",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  subtitle: const Text("Overrides threshold when active"),
                  value: isTimeBasedIrrigationEnabled,
                  onChanged: toggleTimeBasedIrrigation,
                  activeThumbColor: Colors.lightBlue,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SliderCard(
          title: "Water quantity",
          subText: "Water quantity in ml",
          icon: Icons.schedule,
          color: Colors.lightBlue,
          onChanged: setWaterQuantity,
          value: waterQuantity,
          unit: "ml",
          min: 100,
          max: 1000,
          iconBackColor: Colors.blue[50]!,
        ),
        const SizedBox(height: 12),
        if (isTimeBasedIrrigationEnabled) ...[
          if (irrigationFrequency > 24)
            SliderCard(
              key: const ValueKey('irrigation_frequency_days'),
              title: "Irrigation Frequency",
              subText: "How often to irrigate",
              icon: Icons.schedule,
              color: Colors.lightBlue,
              onChanged: (value) {
                setIrrigationFrequency(value * 24);
              },
              value: irrigationFrequency ~/ 24,
              unit: "d",
              min: 1,
              max: 30,
              iconBackColor: Colors.blue[50]!,
            )
          else
            SliderCard(
              key: const ValueKey('irrigation_frequency_hours'),
              title: "Irrigation Frequency",
              subText: "How often to irrigate",
              icon: Icons.schedule,
              color: Colors.lightBlue,
              onChanged: (value) {
                setIrrigationFrequency(value);
              },
              value: irrigationFrequency,
              unit: "h",
              min: 1,
              max: 25,
              iconBackColor: Colors.blue[50]!,
            ),
        ] else ...[
          SliderCard(
            title: "Soil Moisture Threshold",
            subText: "Irrigate when soil moisture is below threshold",
            icon: Icons.water_drop,
            color: Colors.lightBlue,
            onChanged: setSoilMoisture,
            value: soilMoistureThreshold ?? 0,
            unit: "%",
            iconBackColor: Colors.blue[50]!,
          ),
        ],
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
          child: Material(
            color: Colors.transparent,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text(
                    "Humidity threshold Humidification",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  subtitle: const Text(
                    "Humidify when humidity is below target",
                  ),
                  value: !isTimeBasedHumidificationEnabled,
                  onChanged: toggleHumidityThresholdHumidification,
                  activeThumbColor: Colors.blue,
                ),
                SwitchListTile(
                  title: const Text(
                    "Time-Based Humidification",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  subtitle: const Text("Overrides threshold when active"),
                  value: isTimeBasedHumidificationEnabled,
                  onChanged: toggleTimeBasedHumidification,
                  activeThumbColor: Colors.blue,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (isTimeBasedHumidificationEnabled) ...[
          SliderCard(
            title: "Humidification Duration",
            subText: "How long the humidifier runs",
            icon: Icons.timer,
            color: Colors.blue,
            onChanged: setHumidificationDuration,
            value: humidificationDuration,
            unit: "min",
            min: 1,
            max: 60,
            iconBackColor: Colors.blue[50]!,
          ),
          const SizedBox(height: 12),
          if (humidificationFrequency > 24)
            SliderCard(
              key: const ValueKey('humidification_frequency_days'),
              title: "Humidification Frequency",
              subText: "How often to humidify",
              icon: Icons.schedule,
              color: Colors.blue,
              onChanged: (value) {
                setHumidificationFrequency(value * 24);
              },
              value: humidificationFrequency ~/ 24,
              unit: "d",
              min: 1,
              max: 30,
              iconBackColor: Colors.blue[50]!,
            )
          else
            SliderCard(
              key: const ValueKey('humidification_frequency_hours'),
              title: "Humidification Frequency",
              subText: "How often to humidify",
              icon: Icons.schedule,
              color: Colors.blue,
              onChanged: (value) {
                setHumidificationFrequency(value);
              },
              value: humidificationFrequency,
              unit: "h",
              min: 1,
              max: 25,
              iconBackColor: Colors.blue[50]!,
            ),
        ] else ...[
          SliderCard(
            title: "Target Humidity",
            subText: "Optimal humidity level for the plant",
            icon: Icons.air,
            color: Colors.blue,
            onChanged: setTargetHumidity,
            value: targetHumidity,
            unit: "%",
            iconBackColor: Colors.blue[50]!,
          ),
        ],
      ],
    );
  }
}
