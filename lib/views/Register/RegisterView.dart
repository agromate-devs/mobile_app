import 'package:agromate_mobile_app/utils.dart'
    show isValidString, checkValidPassword;
import 'package:agromate_mobile_app/views/Register/registerViewModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RegisterView extends StatelessWidget {
  final RegisterViewModel registerViewModel = Get.put(RegisterViewModel());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Agromate")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          autovalidateMode: AutovalidateMode.onUnfocus,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.name,
                onChanged: registerViewModel.setEmail,
                validator: (value) {
                  var result = isValidString(value);
                  if (result != null) {
                    return result;
                  }
                  if (!GetUtils.isEmail(value!)) {
                    return "Please enter a valid email address";
                  }
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.name,
                onChanged: registerViewModel.setUsername,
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
                onChanged: registerViewModel.setPassword,
                validator: (value) {
                  return checkValidPassword(value);
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Confirm password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (value) {
                  if (value != registerViewModel.registerModel.password) {
                    return "Passwords do not match";
                  }
                },
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  registerViewModel.register();
                },
                child: Text('Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
