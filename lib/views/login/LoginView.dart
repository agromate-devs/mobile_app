import 'package:agromate_mobile_app/utils.dart' show isValidString;
import 'package:agromate_mobile_app/views/login/LoginViewModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Register/RegisterView.dart';

class LoginView extends StatelessWidget {
  final LoginViewModel loginViewModel = Get.put(LoginViewModel());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          autovalidateMode: AutovalidateMode.onUnfocus,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.name,
                onChanged: loginViewModel.setUsername,
                validator: (value) {
                  return isValidString(value);
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                onChanged: loginViewModel.setPassword,
                validator: (value) {
                  return isValidString(value);
                },
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  loginViewModel.login();
                },
                child: Text('Login'),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Get.to(RegisterView());
                },
                child: Text('Register'),
              ),
              TextButton(
                onPressed: () {
                  // Logica per password dimenticata
                },
                child: Text('Forgot password?'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
