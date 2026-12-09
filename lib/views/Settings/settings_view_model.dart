import 'package:agromate/utils.dart';
import 'package:agromate/widgets/password_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'settings_model.dart';
import 'settings_repository.dart';

class SettingsViewModel {
  final settingsBaseRepository = SettingsRepository();
  final settingsPageModel = SettingsModel();
  final FlutterSecureStorage secureStorage =
      GetIt.instance<FlutterSecureStorage>();

  Future<void> changeUsername(BuildContext context) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showCustomAlert(
      context,
      title: 'Change username',
      confirmText: 'Confirm',
      cancelText: 'Cancel',
      content: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'New username',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.name,
              onChanged: (value) {
                settingsPageModel.username = value;
              },
              validator: (value) {
                return isValidStringValidator(value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'New username confirmation',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.name,
              onChanged: (value) {
                settingsPageModel.usernameConfirm = value;
              },
              validator: (value) {
                final result = isValidStringValidator(value);
                if (result != null) {
                  return result;
                }
                if (settingsPageModel.username !=
                    settingsPageModel.usernameConfirm) {
                  return "Username confirmation does not match";
                }
                return null;
              },
            ),
          ],
        ),
      ),
      canProceed: () => formKey.currentState?.validate() ?? false,
      onProceed: () async {
        if ((settingsPageModel.username != settingsPageModel.usernameConfirm) ||
            !isValidString(settingsPageModel.username)) {
          return;
        }
        if (await settingsBaseRepository.updateProfileUsername(
          settingsPageModel.username,
        )) {
          if (!context.mounted) return;
          showAlert(
            context,
            title: "Username change",
            message:
                "The username has been changed successfully! Please login again.",
            onProceed: () async {
              await logoutUser(context);
            },
          );
        }
      },
    );

    controller.dispose();
  }

  Future<void> changeEmail(BuildContext context) async {
    final formKey = GlobalKey<FormState>();

    await showCustomAlert(
      context,
      title: 'Change email',
      confirmText: 'Confirm',
      cancelText: 'Cancel',
      content: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'New email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              onChanged: (value) {
                settingsPageModel.email = value.trim();
              },
              validator: isValidEmailValidator,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'New email confirmation',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              onChanged: (value) {
                settingsPageModel.emailConfirm = value.trim();
              },
              validator: (value) {
                final result = isValidEmailValidator(value);
                if (result != null) {
                  return result;
                }
                if (settingsPageModel.email != settingsPageModel.emailConfirm) {
                  return "Email confirmation does not match";
                }
                return null;
              },
            ),
          ],
        ),
      ),
      canProceed: () => formKey.currentState?.validate() ?? false,
      onProceed: () async {
        if ((settingsPageModel.email != settingsPageModel.emailConfirm) ||
            !isValidEmail(settingsPageModel.email)) {
          return;
        }
        final error = await settingsBaseRepository.updateProfileEmail(
          settingsPageModel.email,
        );
        if (!context.mounted) return;
        showAlert(
          context,
          title: error == null ? "Email change" : "Error",
          message: error ?? "The email has been changed successfully!",
        );
      },
    );
  }

  Future<void> changePassword(BuildContext context) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showCustomAlert(
      context,
      title: 'Change password',
      confirmText: 'Confirm',
      cancelText: 'Cancel',
      content: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PasswordFormField(
              labelText: 'New password',
              onChanged: (value) {
                settingsPageModel.password = value;
              },
              validator: (value) {
                var result = isValidPasswordValidator(value);
                if (result != null) {
                  return result;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            PasswordFormField(
              labelText: 'New password confirmation',
              onChanged: (value) {
                settingsPageModel.passwordConfirm = value;
              },
              validator: (value) {
                var result = isValidStringValidator(value);
                if (result != null) {
                  return result;
                }
                if (settingsPageModel.password !=
                    settingsPageModel.passwordConfirm) {
                  return "Password confirmation does not match";
                }
                return null;
              },
            ),
          ],
        ),
      ),
      canProceed: () => formKey.currentState?.validate() ?? false,
      onProceed: () {
        if ((settingsPageModel.password != settingsPageModel.passwordConfirm) ||
            isValidPasswordValidator(settingsPageModel.password) != null) {
          return;
        }
        settingsBaseRepository.updateProfilePassword(
          settingsPageModel.password,
        );
      },
    );

    controller.dispose();
  }

  void deleteAccount(BuildContext context) {
    // TODO: Show warning about deleting agrosmarts
    showAlert(
      context,
      title: "Delete account",
      message:
          "Are you sure you want to delete your account? All your data will be lost and this action cannot be undone. All your agrosmarts will be unpaired as well.",
      onProceed: () async {
        if (await settingsBaseRepository.deleteAccount(context)) {
          if (!context.mounted) return;
          showAlert(
            context,
            title: "Delete account",
            message: "Your account has been deleted successfully.",
            onProceed: () async {
              await logoutFromAccount(context, secureStorage);
            },
          );
        } else {
          if (!context.mounted) return;
          showAlert(
            context,
            title: "Error",
            message: "Failed to delete account. Please try again.",
          );
        }
      },
      onCancel: () {},
      confirmText: "Yes",
      cancelText: "No",
    );
  }
}
