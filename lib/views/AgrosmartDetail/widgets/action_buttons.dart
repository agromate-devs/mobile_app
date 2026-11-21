import 'package:agromate/widgets/agromate_button.dart';
import 'package:flutter/material.dart';

class ActionButtons extends StatelessWidget {
  static const double verticalSpacing = 16;

  final VoidCallback onHydrate;
  final VoidCallback onHumidify;
  final VoidCallback onModify;
  final VoidCallback onChangeAlias;
  final VoidCallback onSystemInfo;

  const ActionButtons({
    super.key,
    required this.onHydrate,
    required this.onHumidify,
    required this.onModify,
    required this.onChangeAlias,
    required this.onSystemInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        children: [
          _button('Hydrate Now', Icons.water_rounded, Colors.blue, onHydrate),
          const SizedBox(height: verticalSpacing),
          _button(
            'Humidify Now',
            Icons.water_drop_rounded,
            Colors.blue,
            onHumidify,
          ),
          const SizedBox(height: verticalSpacing),
          _button('Modify', Icons.mode, const Color(0xFF2ECC71), onModify),
          const SizedBox(height: verticalSpacing),
          _button(
            'Set alias',
            Icons.mode,
            const Color(0xFF2ECC71),
            onChangeAlias,
          ),
          const SizedBox(height: verticalSpacing),
          _button(
            'System info',
            Icons.info,
            const Color(0xFF00B388),
            onSystemInfo,
          ),
        ],
      ),
    );
  }

  Widget _button(
    String text,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      child: AgromateButton(
        text: text,
        icon: icon,
        onPressed: onPressed,
        color: color,
      ),
    );
  }
}
