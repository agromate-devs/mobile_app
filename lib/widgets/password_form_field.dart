import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import 'password_field_store.dart';

/// A [TextFormField] for passwords: obscured by default, with a show/hide
/// toggle button that appears once the user has typed something.
///
/// The visibility state lives in a [PasswordFieldStore] owned by this widget
/// instance, so it is discarded together with the widget (e.g. when the
/// dialog containing it is closed).
class PasswordFormField extends StatelessWidget {
  final String labelText;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextEditingController? controller;

  final _store = PasswordFieldStore();

  PasswordFormField({
    super.key,
    required this.labelText,
    this.hintText,
    this.onChanged,
    this.validator,
    this.controller,
  }) {
    if (controller != null) {
      _store.setHasInput(controller!.text);
    }
  }

  void _onChanged(String value) {
    _store.setHasInput(value);
    onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) => TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          border: const OutlineInputBorder(),
          // Always reserve the icon space so the field width does not change
          // when the toggle appears (dialogs size to their content's width).
          suffixIcon: Visibility(
            visible: _store.hasInput,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: IconButton(
              iconSize: 20,
              icon: Icon(
                _store.isVisible ? Icons.visibility_off : Icons.visibility,
              ),
              tooltip: _store.isVisible ? 'Hide password' : 'Show password',
              onPressed: _store.toggleVisibility,
            ),
          ),
        ),
        obscureText: !_store.isVisible,
        autocorrect: false,
        enableSuggestions: false,
        onChanged: _onChanged,
        validator: validator,
      ),
    );
  }
}
