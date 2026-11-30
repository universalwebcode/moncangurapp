import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

const _channelId = 'moncangur_avisos';
const _channel = AndroidNotificationChannel(
  _channelId,
  'Avisos',
  description: 'Reservas, mensajes y avisos de Mon Cangur',
  importance: Importance.high,
);

final _local = FlutterLocalNotificationsPlugin();
var _refreshBound = false;

/// Stores the device token and shows a banner when a push arrives with the app open.
/// Fails quietly when this build cannot reach Firebase Messaging.
Future<void> registerDevicePush(Future<void> Function(String token) save) async {
  if (kIsWeb) return;
  try {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _local.initialize(settings: const InitializationSettings(android: android));
    await _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(_channel);

    final messaging = FirebaseMessaging.instance;
    if (!_refreshBound) {
      _refreshBound = true;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      FirebaseMessaging.onMessage.listen((message) {
        final notice = message.notification;
        final title = notice?.title ?? '';
        final body = notice?.body ?? '';
        if (title.isEmpty && body.isEmpty) return;
        _local.show(
          id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
          title: title.isEmpty ? 'Mon Cangur' : title,
          body: body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              'Avisos',
              channelDescription: 'Reservas, mensajes y avisos de Mon Cangur',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
        );
      });
      messaging.onTokenRefresh.listen((next) {
        if (next.isNotEmpty) save(next);
      });
    }
    final token = await messaging.getToken();
    if (token != null && token.isNotEmpty) await save(token);
  } catch (_) {}
}
