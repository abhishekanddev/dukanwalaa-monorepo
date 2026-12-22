import 'package:vendor/services/app_links_service.dart';
import 'package:vendor/utils/controller.dart';
import 'package:vendor/utils/utility.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'channels.dart';

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  kPrint('\n=== BACKGROUND MESSAGE RECEIVED ===');
  kPrint('Message ID: ${message.messageId}');
  kPrint('Sent Time: ${message.sentTime}');
  
  // Log notification payload
  if (message.notification != null) {
    kPrint('\n=== BACKGROUND NOTIFICATION PAYLOAD ===');
    kPrint('Title: ${message.notification?.title}');
    kPrint('Body: ${message.notification?.body}');
  }

  // Log data payload
  kPrint('\n=== BACKGROUND DATA PAYLOAD ===');
  message.data.forEach((key, value) {
    kPrint('$key: $value');
  });

  // Check for click action and deep link
  kPrint('\n=== CHECKING NOTIFICATION DATA ===');
  String? clickAction = message.data['click_action'];
  String? deepLink = message.data['deepLink']; // The backend sends this directly

  kPrint('Click Action: $clickAction');
  kPrint('Deep Link: $deepLink');

  if (deepLink != null && deepLink.isNotEmpty) {
    kPrint('Deep link value: $deepLink');
    try {
      final uri = Uri.parse(deepLink);
      final appLinksService = getAppLinksService();
      appLinksService.handleAppLink(uri);
      kPrint('Deep link handled successfully');
    } catch (e, stackTrace) {
      kPrint('\n=== BACKGROUND DEEP LINK ERROR ===');
      kPrint('Error Type: ${e.runtimeType}');
      kPrint('Error Message: $e');
      kPrint('Stack Trace: $stackTrace');
    }
  } else {
    kPrint('No deep link key found in data payload');
    kPrint('Available data keys: ${message.data.keys.join(', ')}');
  }
}

Future<void> firebaseMessagingForegroundHandler() async {

  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    kPrint('=== NOTIFICATION RECEIVED ===');
    
    // Log notification payload
    if (message.notification != null) {
      kPrint('\n=== NOTIFICATION PAYLOAD ===');
      kPrint('Title: ${message.notification?.title}');
      kPrint('Body: ${message.notification?.body}');
      kPrint('Android Properties: ${message.notification?.android?.toString()}');
    } else {
      kPrint('\n=== NO NOTIFICATION PAYLOAD ===');
    }

    // Log data payload
    kPrint('\n=== DATA PAYLOAD ===');
    kPrint('Raw message: $message');
    kPrint('Data map type: ${message.data.runtimeType}');
    kPrint('Data contents:');
    if (message.data.isEmpty) {
      kPrint('Data payload is empty');
    } else {
      message.data.forEach((key, value) {
        kPrint('  $key: $value (${value.runtimeType})');
      });
    }

    // Check for click action
    if (message.data.containsKey('click_action')) {
      kPrint('Click action found: ${message.data['click_action']}');
    }

    // Process notification content
    String? title;
    String? body;
    Map<String, dynamic> data = Map<String, dynamic>.from(message.data);
    
    kPrint('\n=== PROCESSING NOTIFICATION ===');
    
    // Try to get title and body from notification payload first
    if (message.notification != null) {
      title = message.notification?.title;
      body = message.notification?.body;
      kPrint('From notification payload:');
      kPrint('Title: $title');
      kPrint('Body: $body');
    }
    
    // If either is missing, try to get from data payload
    if (title == null || body == null) {
      title ??= data['title'] as String?;
      body ??= data['body'] as String?;
      kPrint('From data payload:');
      kPrint('Title: $title');
      kPrint('Body: $body');
    }

    if (title != null || body != null) {
      // Check for click action and deep link
      kPrint('\n=== CHECKING NOTIFICATION DATA ===');
      String? clickAction = data['click_action'];
      String? deepLink = data['deepLink']; // The backend sends this directly

      kPrint('Click Action: $clickAction');
      kPrint('Deep Link: $deepLink');
      
      if (deepLink == null || deepLink.isEmpty) {
        kPrint('No deep link found in data payload');
        kPrint('Available data keys: ${data.keys.join(', ')}');
      }

      // Determine which channel to use based on the deep link
      AndroidNotificationChannel channel;
      if (deepLink != null && deepLink.contains('/order/')) {
        // If deep link contains order, use order channel
        channel = androidCreateOrderNFChannel;
      } else {
        channel = androidNotificationChannel;
      }

      kPrint('Using notification channel: ${channel.id}');

      try {
        kPrint('\n=== SHOWING NOTIFICATION ===');
        kPrint('Final Title: $title');
        kPrint('Final Body: $body');
        kPrint('Channel ID: ${channel.id}');
        kPrint('Channel Name: ${channel.name}');
        kPrint('Deep Link: $deepLink');

        final flutterLocalNotificationsPlugin = Get.find<FlutterLocalNotificationsPlugin>();
        
        // Verify plugin is registered
        if (!Get.isRegistered<FlutterLocalNotificationsPlugin>()) {
          throw Exception('FlutterLocalNotificationsPlugin not registered with GetX');
        }
        
        kPrint('Attempting to show notification...');
        await flutterLocalNotificationsPlugin.show(
          message.hashCode,
          title,  // Use processed title
          body,   // Use processed body
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              importance: channel.importance,
              priority: Priority.high,
              category: AndroidNotificationCategory.event,
              sound: channel.sound,
              playSound: channel.playSound,
              enableVibration: channel.enableVibration,
              channelShowBadge: true,
              icon: 'notification',
            ),
          ),
          payload: deepLink,
        );
        kPrint('Notification shown successfully');
      } catch (e, stackTrace) {
        kPrint('\n=== NOTIFICATION ERROR ===');
        kPrint('Error Type: ${e.runtimeType}');
        kPrint('Error Message: $e');
        kPrint('Stack Trace: $stackTrace');
      }
    }
  });
}

Future<void> initializeLocalNotifications(
    FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin) async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('notification');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      // Handle notification click
      if (response.payload != null) {
        // If the notification has a deep link payload, process it
        final uri = Uri.parse(response.payload!);
        final appLinksService = getAppLinksService();
        appLinksService.handleAppLink(uri);
      }
    },
  );
}
