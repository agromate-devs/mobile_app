import 'package:agromate/widgets/plant_settings/color_picker_selector.dart';
import 'package:agromate/widgets/plant_settings/range_slider_card.dart';
import 'package:agromate/widgets/plant_settings/slider_card.dart';
import 'package:agromate/widgets/plant_settings/time_picker.dart';
import 'package:flutter/material.dart';

import '../../models/Plant.dart';

class AtmosphereSettingsSection extends StatelessWidget {
  final RangeValues temperatureRange;
  final Function(RangeValues) setTemperatureRange;
  final int lightIntensity;
  final Function(int) setLightIntensity;
  final String lightDuration;
  final TimeOfDay lightStartTime;
  final ValueChanged<TimeOfDay> setLightStartTime;
  final TimeOfDay lightEndTime;
  final ValueChanged<TimeOfDay> setLightEndTime;
  final Color lightColor;
  final Function(Color) setLightColor;
  final bool disableLight;
  final Function(bool) disableLightCallback;

  const AtmosphereSettingsSection({
    super.key,
    required this.temperatureRange,
    required this.setTemperatureRange,
    required this.lightIntensity,
    required this.setLightIntensity,
    required this.lightDuration,
    required this.lightStartTime,
    required this.setLightStartTime,
    required this.lightEndTime,
    required this.setLightEndTime,
    required this.lightColor,
    required this.setLightColor,
    required this.disableLight,
    required this.disableLightCallback,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
          onChanged: setTemperatureRange,
          value: temperatureRange,
          unit: "°C",
          min: 0,
          max: 50,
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
          child: SwitchListTile(
            title: const Text(
              "Disable light",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A5F),
              ),
            ),
            subtitle: const Text("Disable artificial light illumination"),
            value: disableLight,
            onChanged: disableLightCallback,
            activeThumbColor: Colors.lightBlue,
          ),
        ),
        const SizedBox(height: 12),

        SliderCard(
          title: "Light Intensity",
          subText: "0 = no light, 10 = full intensity",
          icon: Icons.wb_sunny,
          color: const Color.fromARGB(255, 238, 210, 12),
          onChanged: setLightIntensity,
          value: lightIntensity,
          iconBackColor: Colors.yellow[50]!,
          unit: "/ 10",
          min: 0,
          max: 10,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.yellow[50],
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.access_time,
                            color: Color.fromARGB(255, 238, 210, 12),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            "Light Duration",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3A5F),
                            ),
                          ),
                        ),
                        Text(
                          lightDuration,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 238, 210, 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Padding(
                        padding: const EdgeInsetsGeometry.fromLTRB(8, 0, 8, 8),
                        child: TimePicker(
                          description: "Start Time",
                          time: lightStartTime,
                          onTimeChanged: setLightStartTime,
                          enabled: !disableLight,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsGeometry.fromLTRB(8, 0, 8, 8),
                        child: TimePicker(
                          description: "End Time",
                          time: lightEndTime,
                          onTimeChanged: setLightEndTime,
                          enabled: !disableLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ColorPickerSelector(
          colors: Plant.defaultColors,
          selectedColor: lightColor,
          onColorSelected: setLightColor,
        ),
      ],
    );
  }
}
