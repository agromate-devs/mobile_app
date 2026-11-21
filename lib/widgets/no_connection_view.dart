import 'package:flutter/material.dart';

import 'agromate_button.dart';

/// Shown when the device has no network connection, with a retry button.
/// Icon and texts can be customized to reuse it for other connection errors,
/// e.g. when the server is unreachable.
class NoConnectionView extends StatelessWidget {
  final VoidCallback onRetry;
  final IconData icon;
  final String title;
  final String message;

  const NoConnectionView({
    super.key,
    required this.onRetry,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 80, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AgromateButton(
                  text: 'Retry',
                  icon: Icons.refresh,
                  onPressed: onRetry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
