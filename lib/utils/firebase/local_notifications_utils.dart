import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final _localNotifications = FlutterLocalNotificationsPlugin();

// Must match the default_notification_channel_id in AndroidManifest.xml, so
// that foreground and background notifications use the same channel
const _channel = AndroidNotificationChannel(
  'agromate_notifications',
  'Agromate notifications',
  description: 'Notifications about your plants',
  importance: Importance.high,
);

// FCM doesn't show notifications on Android while the app is in foreground,
// it only delivers them to onMessage: show them with a local notification.
// Must be called once at app startup, after Firebase.initializeApp().
Future<void> setupForegroundNotifications() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

  try {
    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    FirebaseMessaging.onMessage.listen(_showNotification);
  } catch (e) {
    debugPrint("Error during local notifications setup: $e");
  }
}

Future<void> _showNotification(RemoteMessage message) async {
  // Data-only messages have no notification block, fall back to data fields
  final title = message.notification?.title ?? message.data['title'];
  final body = message.notification?.body ?? message.data['body'];
  if (title == null && body == null) return;

  await _localNotifications.show(
    id: message.messageId.hashCode,
    title: title,
    body: body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        _channel.id,
        _channel.name,
        channelDescription: _channel.description,
        importance: Importance.high,
        priority: Priority.high,
      ),
    ),
  );
}
