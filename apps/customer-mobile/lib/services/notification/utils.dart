import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

Future<void> requestNotificationPermissions(
    flutterLocalNotificationsPlugin) async {
  if (Platform.isIOS || Platform.isMacOS) {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  } else if (Platform.isAndroid) {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    // Request permission for Android 13 and above
    await androidImplementation?.requestNotificationsPermission();
    
    // Enable foreground service notifications
    await androidImplementation?.getNotificationChannels();
  }
}
