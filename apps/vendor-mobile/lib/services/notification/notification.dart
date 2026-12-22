import 'dart:math';

import 'package:vendor/model/order.dart';
import 'package:vendor/services/notification/channels.dart';
import 'package:vendor/services/notification/listeners.dart';
import 'package:vendor/services/notification/utils.dart';
import 'package:vendor/utils/controller.dart';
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
    // Register FlutterLocalNotificationsPlugin with GetX
    if (!Get.isRegistered<FlutterLocalNotificationsPlugin>()) {
      Get.put(flutterLocalNotificationsPlugin);
    }
  }

  initialiseNotificationService() async {
    // Initialize notification channels first
    await setupFlutterNotifications();
    // Request permissions
    await requestNotificationPermissions(flutterLocalNotificationsPlugin);
    // Initialize local notifications
    await initializeLocalNotifications(flutterLocalNotificationsPlugin);
    // Set up message handlers
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    await firebaseMessagingForegroundHandler();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Handle background notification clicks
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationClick(message);
    });
  }

  void _handleNotificationClick(RemoteMessage message) {
    if (message.data.containsKey('deepLink')) {
      final uri = Uri.parse(message.data['deepLink']);
      final appLinksService = getAppLinksService();
      appLinksService.handleAppLink(uri);
    }
  }

  Future<void> setupFlutterNotifications() async {
    final androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      // Create notification channel groups first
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

  // Order specific notifications
  void newOrderNotificationV(Order order) {
    showNotificationWithDeepLink(
      title: 'New Order Received',
      body: '${order.name} has placed order',
      deepLink: 'dukanwalaa://app/order/${order.id}',
      customChannel: newOrderNFChannel,
    );
  }

  void updateOrderNotificationC({
    required String title,
    required String subTitle,
    String? orderId,
  }) {
    if (orderId != null) {
      showNotificationWithDeepLink(
        title: title,
        body: subTitle,
        deepLink: 'dukanwalaa://app/order/$orderId',
        customChannel: updateOrderNFChannel,
      );
    }
  }

  // Product notifications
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

  // Category notifications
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

  // Banner/Promotion notifications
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

  // Search notifications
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

  // Download File Notifications
  void showFileNotification({
    required String title,
    required String body,
    required String fileLocation,
  }) {
    showNotificationWithDeepLink(
        title: title,
        body: body,
        deepLink: 'dukanwalaa://app/file?query=$fileLocation',
        customChannel: downloadFileChannel);
  }
}
