import 'package:flutter/material.dart';

class TimePicker extends StatelessWidget {
  final String description;
  final TimeOfDay time;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final bool enabled;

  const TimePicker({
    super.key,
    required this.description,
    required this.time,
    required this.onTimeChanged,
    this.enabled = true,
  });

  Future<void> _pickTime(BuildContext context) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: time,
    );

    if (!context.mounted || selectedTime == null) {
      return;
    }

    onTimeChanged(selectedTime);
  }

  String _formatTimeOfDay(TimeOfDay timeOfDay) {
    final hour = timeOfDay.hour.toString().padLeft(2, '0');
    final minute = timeOfDay.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(description),
        const SizedBox(height: 6),
        Opacity(
          opacity: enabled ? 1 : 0.5,
          child: InkWell(
            onTap: enabled ? () => _pickTime(context) : null,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            child: Container(
              width: 100,
              height: 40,
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 227, 232, 227),
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                border: BoxBorder.all(color: const Color(0xFF2ECC71), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _formatTimeOfDay(time),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
