import 'package:agromate/utils.dart' show isValidStringValidator;
import 'package:agromate/views/login/login_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../ForgotPassword/forgot_password_view.dart';
import '../Register/register_view.dart';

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
              Observer(
                builder: (_) => TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: const OutlineInputBorder(),
                    suffixIcon: !loginViewModel.hasPasswordInput
                        ? null
                        : IconButton(
                            iconSize: 20,
                            icon: Icon(
                              loginViewModel.isPasswordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            tooltip: loginViewModel.isPasswordVisible
                                ? 'Hide password'
                                : 'Show password',
                            onPressed: loginViewModel.togglePasswordVisibility,
                          ),
                  ),
                  obscureText: !loginViewModel.isPasswordVisible,
                  onChanged: loginViewModel.setPassword,
                  validator: (value) {
                    return isValidStringValidator(value);
                  },
                ),
              ),
              Align(
                alignment: AlignmentGeometry.topLeft,
                child: TextButton(
                  child: const Text(
                    "Forgot password?",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ForgotPasswordView(
                          initialEmail: loginViewModel.username,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  await loginViewModel.login(context);
                },
                child: const Text('Login'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => RegisterView()),
                  );
                },
                child: const Text('Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
