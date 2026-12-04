import 'package:flutter/material.dart';

/// Displays a simple modal alert dialog with a title and confirm/cancel actions.
///
/// The dialog cannot be dismissed by tapping outside.
/// - [context]: The current build context.
/// - [onProceed]: Optional callback invoked when the user confirms.
/// - [onCancel]: Optional callback invoked when the user cancels. If not provided, the cancel button will not be shown.
/// - [title]: Title displayed at the top of the dialog.
/// - [confirmText]: Label for the confirm button (default: 'Ok').
/// - [cancelText]: Label for the cancel button (default: 'Cancel').
Future<void> showAlert(
  BuildContext context, {
  VoidCallback? onProceed,
  VoidCallback? onCancel,
  required String title,
  required String message,
  String confirmText = 'Ok',
  String cancelText = 'Cancel',
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          if (onCancel != null)
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onCancel.call();
              },
              child: Text(
                cancelText,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              onProceed?.call();
            },
            child: Text(
              confirmText,
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// Displays a custom modal alert dialog with a title, custom widget content, and confirm/cancel actions.
///
/// The dialog cannot be dismissed by tapping outside.
/// - [context]: The current build context.
/// - [onProceed]: Optional callback invoked when the user confirms.
/// - [onCancel]: Optional callback invoked when the user cancels. If not provided, the cancel button will not be shown.
/// - [title]: Title displayed at the top of the dialog.
/// - [content]: Widget displayed as the dialog content.
/// - [confirmText]: Label for the confirm button (default: 'Ok').
/// - [cancelText]: Label for the cancel button (default: 'Cancel').
/// - [canProceed]: Optional check run when the user confirms. If it returns false the dialog stays open
///   and [onProceed] is not called (e.g. to show form validation errors).
Future<void> showCustomAlert(
  BuildContext context, {
  VoidCallback? onProceed,
  bool Function()? canProceed,
  VoidCallback? onCancel,
  required String title,
  required Widget content,
  String confirmText = 'Ok',
  String cancelText = 'Cancel',
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: content,
        actions: <Widget>[
          if (cancelText != "")
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onCancel?.call();
              },
              child: Text(
                cancelText,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (confirmText != "")
            TextButton(
              onPressed: () {
                if (canProceed != null && !canProceed()) return;
                Navigator.of(dialogContext).pop();
                onProceed?.call();
              },
              child: Text(
                confirmText,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      );
    },
  );
}
