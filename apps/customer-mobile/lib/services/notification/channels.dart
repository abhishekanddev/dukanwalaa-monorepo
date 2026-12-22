import 'package:flutter_local_notifications/flutter_local_notifications.dart';

const AndroidNotificationChannel androidNotificationChannel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  description: 'This channel is used for important notifications.',
  playSound: true,
  sound: RawResourceAndroidNotificationSound('o_notification'),
  enableVibration: true,
  importance: Importance.high,
);

const AndroidNotificationChannel androidCreateOrderNFChannel = AndroidNotificationChannel(
  'new_order_channel',
  'New Order Notifications',
  description: 'This channel is used for new order notifications.',
  playSound: true,
  sound: RawResourceAndroidNotificationSound('o_notification'),
  enableVibration: true,
  showBadge: true,
  groupId: 'orders_group',
  importance: Importance.high,
);

const AndroidNotificationChannel androidUpdateOrderNFChannel = AndroidNotificationChannel(
  'update_order_channel',
  'Order Update Notifications',
  description: 'This channel is used for order update notifications.',
  playSound: true,
  sound: RawResourceAndroidNotificationSound('o_notification'),
  enableVibration: true,
  showBadge: true,
  groupId: 'orders_group',
  importance: Importance.high,
);


const AndroidNotificationChannel androidDownloadFileChannel = AndroidNotificationChannel(
  'file_channel',
  'File Notifications',
  description: 'This channel is used for file notifications.',
  playSound: true,
  // sound: RawResourceAndroidNotificationSound('o_notification'),
  enableVibration: true,
  showBadge: true,
  groupId: 'file_group',
  importance: Importance.high,
);