import 'package:agromate/utils.dart';
import 'package:agromate/views/Register/register_view_model.dart';
import 'package:flutter/material.dart';

class RegisterView extends StatelessWidget {
  final RegisterViewModel registerViewModel = RegisterViewModel();

  RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Agromate")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          autovalidateMode: AutovalidateMode.onUnfocus,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.name,
                onChanged: registerViewModel.setEmail,
                validator: (value) {
                  var result = isValidStringValidator(value);
                  if (result != null) {
                    return result;
                  }
                  if (isValidEmailValidator(value!) != null) {
                    return "Please enter a valid email address";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.name,
                onChanged: registerViewModel.setUsername,
                validator: (value) {
                  final result = isValidStringValidator(value);
                  if (result != null) {
                    return result;
                  }

                  if (value!.length > 16) {
                    return "Username can not be longer than 16 characters";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                onChanged: registerViewModel.setPassword,
                validator: (value) {
                  return isValidPasswordValidator(value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Confirm password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (value) {
                  if (value != registerViewModel.registerModel.password) {
                    return "Passwords do not match";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  registerViewModel.register(context);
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
