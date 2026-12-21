import 'package:agromate/utils.dart' show isValidStringValidator;
import 'package:agromate/views/login/login_view_model.dart';
import 'package:agromate/widgets/password_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

class LoginView extends StatelessWidget {
  final LoginViewModel loginViewModel = LoginViewModel();

  LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          autovalidateMode: AutovalidateMode.onUnfocus,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.name,
                onChanged: loginViewModel.setUsername,
                validator: (value) {
                  return isValidStringValidator(value);
                },
              ),
              const SizedBox(height: 16),
              PasswordFormField(
                labelText: 'Password',
                onChanged: loginViewModel.setPassword,
                validator: (value) {
                  return isValidStringValidator(value);
                },
              ),
              Align(
                alignment: AlignmentGeometry.topLeft,
                child: TextButton(
                  child: const Text(
                    "Forgot password?",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: () => loginViewModel.openForgotPassword(context),
                ),
              ),
              const SizedBox(height: 16),
              Observer(
                builder: (context) {
                  final cooldown = loginViewModel.loginModel.cooldownSeconds;
                  return ElevatedButton(
                    // Disabled while the server asks to wait (Retry-After)
                    onPressed: cooldown > 0
                        ? null
                        : () async {
                            await loginViewModel.login(context);
                          },
                    child: Text(
                      cooldown > 0 ? 'Retry in ${cooldown}s' : 'Login',
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => loginViewModel.openRegister(context),
                child: const Text('Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
