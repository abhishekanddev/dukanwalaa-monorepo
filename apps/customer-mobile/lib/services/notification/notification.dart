import 'dart:math';

import 'package:dukannwalaa/services/notification/channels.dart';
import 'package:dukannwalaa/services/notification/listeners.dart';
import 'package:dukannwalaa/services/notification/utils.dart';
import 'package:dukannwalaa/utility/controller.dart';
import 'package:dukannwalaa/utility/downloader.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

class NotificationService {
  late AndroidNotificationChannel channel;
  late AndroidNotificationChannel newOrderNFChannel;
  late AndroidNotificationChannel updateOrderNFChannel;
  late AndroidNotificationChannel downloadFileChannel;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  NotificationService() {
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    channel = androidNotificationChannel;
    newOrderNFChannel = androidCreateOrderNFChannel;
    updateOrderNFChannel = androidUpdateOrderNFChannel;
    downloadFileChannel = androidDownloadFileChannel;

    if (!Get.isRegistered<FlutterLocalNotificationsPlugin>()) {
      Get.put(flutterLocalNotificationsPlugin);
    }
  }

  initialiseNotificationService() async {
    // Critical initialization first
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Register background handler immediately
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Register message opened handler
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationClick(message);
    });

    // Defer non-critical initialization to after UI is displayed
    Future.microtask(() async {
      await setupFlutterNotifications();
      await requestNotificationPermissions(flutterLocalNotificationsPlugin);
      await initializeLocalNotifications(flutterLocalNotificationsPlugin);
      await firebaseMessagingForegroundHandler();
    });
  }

  void _handleNotificationClick(RemoteMessage message) {
    if (message.data.containsKey('deepLink')) {
      final uri = Uri.parse(message.data['deepLink']);
      getAppLinksService().handleAppLink(uri);
    }
  }

  Future<void> setupFlutterNotifications() async {
    final androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannelGroup(
        const AndroidNotificationChannelGroup(
          'orders_group',
          'Orders',
          description: 'Notifications related to orders',
        ),
      );

      // Create all notification channels
      await androidImplementation.createNotificationChannel(
        AndroidNotificationChannel(
          channel.id,
          channel.name,
          description: channel.description,
          importance: channel.importance,
          playSound: channel.playSound,
          sound: channel.sound,
          enableVibration: channel.enableVibration,
        ),
      );

      await androidImplementation.createNotificationChannel(
        AndroidNotificationChannel(
          newOrderNFChannel.id,
          newOrderNFChannel.name,
          description: newOrderNFChannel.description,
          importance: newOrderNFChannel.importance,
          playSound: newOrderNFChannel.playSound,
          sound: newOrderNFChannel.sound,
          enableVibration: newOrderNFChannel.enableVibration,
          groupId: 'orders_group',
        ),
      );

      await androidImplementation.createNotificationChannel(
        AndroidNotificationChannel(
          updateOrderNFChannel.id,
          updateOrderNFChannel.name,
          description: updateOrderNFChannel.description,
          importance: updateOrderNFChannel.importance,
          playSound: updateOrderNFChannel.playSound,
          sound: updateOrderNFChannel.sound,
          enableVibration: updateOrderNFChannel.enableVibration,
          groupId: 'orders_group',
        ),
      );
    }
  }

  /// Generic local notification with deep link
  void showNotificationWithDeepLink({
    required String title,
    required String body,
    required String deepLink,
    AndroidNotificationChannel? customChannel,
  }) {
    flutterLocalNotificationsPlugin.show(
      Random().nextInt(100),
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          customChannel?.id ?? channel.id,
          customChannel?.name ?? channel.name,
          channelDescription: customChannel?.description ?? channel.description,
          importance: customChannel?.importance ?? Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.event,
          sound: const RawResourceAndroidNotificationSound('o_notification'),
          playSound: true,
          enableVibration: true,
          channelShowBadge: true,
          icon: 'notification',
        ),
      ),
      payload: deepLink,
    );
  }

  /// Show notification with big image and deep link
  static Future<void> showNotification({
    required String title,
    required String body,
    required String? deepLink,
    required String imageUrl,
  }) async {
    AndroidNotificationChannel selectedChannel =
        deepLink != null && deepLink.contains('/order/')
            ? androidCreateOrderNFChannel
            : androidNotificationChannel;

    kPrint('Sending notification to channel: ${selectedChannel.id}');

    final notificationsPlugin = Get.find<FlutterLocalNotificationsPlugin>();

    String? imagePath;
    try {
      imagePath =
          await Downloader.downloadAndSaveFile(imageUrl, 'notif_image.jpg');
    } catch (e) {
      kPrint('Image download failed: $e');
    }

    final bigPictureStyle = imagePath != null
        ? BigPictureStyleInformation(
            FilePathAndroidBitmap(imagePath),
            contentTitle: title,
            summaryText: body,
          )
        : null;

    await notificationsPlugin.show(
      Random().nextInt(100),
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          selectedChannel.id,
          selectedChannel.name,
          channelDescription: selectedChannel.description,
          importance: selectedChannel.importance,
          priority: Priority.high,
          category: AndroidNotificationCategory.event,
          sound: selectedChannel.sound,
          playSound: true,
          enableVibration: true,
          channelShowBadge: true,
          icon: 'notification',
          styleInformation: bigPictureStyle,
        ),
      ),
      payload: deepLink,
    );
  }

  /// Order-specific notifications
  void newOrderNotificationV(String orderId, String customerName) {
    showNotificationWithDeepLink(
      title: 'New Order Received',
      body: '$customerName has placed an order',
      deepLink: 'dukanwalaa://app/order/$orderId',
      customChannel: newOrderNFChannel,
    );
  }

  void updateOrderNotificationC({
    required String title,
    required String subTitle,
    required String orderId,
  }) {
    showNotificationWithDeepLink(
      title: title,
      body: subTitle,
      deepLink: 'dukanwalaa://app/order/$orderId',
      customChannel: updateOrderNFChannel,
    );
  }

  /// Product notifications
  void showProductNotification({
    required String title,
    required String body,
    required String productId,
  }) {
    showNotificationWithDeepLink(
      title: title,
      body: body,
      deepLink: 'dukanwalaa://app/product/$productId',
    );
  }

  /// Category notifications
  void showCategoryNotification({
    required String title,
    required String body,
    required String categoryId,
  }) {
    showNotificationWithDeepLink(
      title: title,
      body: body,
      deepLink: 'dukanwalaa://app/category/$categoryId',
    );
  }

  /// Banner / Promotion
  void showBannerNotification({
    required String title,
    required String body,
    required String bannerId,
  }) {
    showNotificationWithDeepLink(
      title: title,
      body: body,
      deepLink: 'dukanwalaa://app/banner/$bannerId',
    );
  }

  /// Search Notifications
  void showSearchNotification({
    required String title,
    required String body,
    required String searchQuery,
  }) {
    showNotificationWithDeepLink(
      title: title,
      body: body,
      deepLink: 'dukanwalaa://app/search?query=$searchQuery',
    );
  }

  /// File Notifications
  void showFileNotification({
    required String title,
    required String body,
    required String fileLocation,
  }) {
    showNotificationWithDeepLink(
      title: title,
      body: body,
      deepLink: 'dukanwalaa://app/file?query=$fileLocation',
      customChannel: downloadFileChannel,
    );
  }
}
