import 'package:flutter/material.dart';

const _green = Color(0xFF2ECC71);

/// Switches of the admin pages, in the green of the app buttons. A switch on
/// but disabled (e.g. a permission that comes from a role) stays light green,
/// so it doesn't look off.
final adminSwitchTheme = SwitchThemeData(
  thumbColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? Colors.white : null,
  ),
  trackColor: WidgetStateProperty.resolveWith((states) {
    if (!states.contains(WidgetState.selected)) return null;
    return states.contains(WidgetState.disabled)
        ? _green.withValues(alpha: 0.35)
        : _green;
  }),
  trackOutlineColor: WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? Colors.transparent : null,
  ),
);
