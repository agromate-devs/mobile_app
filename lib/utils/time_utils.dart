import 'package:flutter/material.dart';

String formatTimestamp(String timestamp, {bool shortTimestamp = false}) {
  try {
    final splitTimestamp = timestamp.split("T");
    return "${splitTimestamp[0]} ${splitTimestamp[1].split(".").first}";
  } catch (e) {
    debugPrint("Error parsing timestamp: $e");
    return timestamp;
  }
}

String timeOfDayToString(TimeOfDay time) {
  final h = time.hour.toString().padLeft(2, '0');
  final m = time.minute.toString().padLeft(2, '0');
  return '$h:$m';
}
