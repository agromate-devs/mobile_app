import 'package:flutter/material.dart';

class LogOutButton extends StatelessWidget {
  final Future<void> Function() onLogout;

  const LogOutButton({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsetsGeometry.symmetric(horizontal: 20),
          child: ElevatedButton(
            onPressed: () async {
              await onLogout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [Icon(Icons.logout), Text("Logout")],
            ),
          ),
        ),
      ),
    );
  }
}
