import 'package:flutter/material.dart';

import '../../utils.dart';
import 'forgot_password_view_model.dart';

class ForgotPasswordView extends StatelessWidget {
  final ForgotPasswordViewModel forgotPasswordViewModel;

  ForgotPasswordView({super.key, String initialEmail = ''})
    : forgotPasswordViewModel = ForgotPasswordViewModel(
        initialEmail: initialEmail,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agromate')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          autovalidateMode: AutovalidateMode.onUnfocus,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Enter your email address and we will send you instructions to reset your password.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: forgotPasswordViewModel.forgotPasswordModel.email,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                onChanged: forgotPasswordViewModel.setEmail,
                validator: (value) {
                  return isValidEmailValidator(value);
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (!forgotPasswordViewModel.isValidEmailForm()) {
                    return;
                  }
                  await forgotPasswordViewModel.sendResetRequest(context);
                },
                child: const Text('Send reset instructions'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
