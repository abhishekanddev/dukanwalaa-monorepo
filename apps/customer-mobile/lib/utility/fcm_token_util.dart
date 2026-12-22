import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:dukannwalaa/utility/utility.dart';

class FCMTokenUtil {
  /// Get the FCM token for push notifications
  /// Returns the token or null if there was an error
  static Future<String?> getToken() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      kPrint('Error getting FCM token: $e');
      return null;
    }
  }
}