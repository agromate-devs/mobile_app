import 'package:flutter/material.dart';

import '../../utils.dart';
import 'forgot_password_model.dart';
import 'forgot_password_repository.dart';

class ForgotPasswordViewModel {
  final ForgotPasswordModel forgotPasswordModel;
  final ForgotPasswordRepository forgotPasswordRepository =
      ForgotPasswordRepository();

  ForgotPasswordViewModel({String initialEmail = ''})
    : forgotPasswordModel = ForgotPasswordModel(email: initialEmail);

  void setEmail(String value) {
    forgotPasswordModel.email = value;
  }

  bool isValidEmailForm() {
    return isValidEmail(forgotPasswordModel.email);
  }

  Future<void> sendResetRequest(BuildContext context) async {
    try {
      final success = await forgotPasswordRepository.sendResetRequest(
        forgotPasswordModel.email,
      );

      if (!context.mounted) return;

      if (!success) {
        await showAlert(
          context,
          title: 'Request failed',
          message:
              'Unable to send the password reset request. Please try again.',
        );
        return;
      }

      await showAlert(
        context,
        title: 'Request sent',
        message:
            'If an account exists for this email, you will receive password reset instructions.',
      );
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (!context.mounted) return;
      await showAlert(
        context,
        title: 'Request failed',
        message: 'Unable to send the password reset request. Please try again.',
      );
    }
  }
}
