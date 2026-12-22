import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukannwalaa/bindings/service_binding.dart';
import 'package:dukannwalaa/common/constant/constant.dart';
import 'package:dukannwalaa/firebase_options.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/app_links_service.dart';
import 'package:dukannwalaa/services/notification/notification.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

// Global reference to notification plugin
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> initServices() async {
  try {
    Get.log('starting services ...');
    await GetStorage.init();
    await Firebase.initializeApp(
        name: 'Dukanwalaa', options: DefaultFirebaseOptions.currentPlatform);
    FirebaseFirestore.instance.settings =
        const Settings(persistenceEnabled: true);
    await NotificationService().initialiseNotificationService();

    // Admob
    await MobileAds.instance.initialize();
    RequestConfiguration configuration = RequestConfiguration(
      testDeviceIds: ['08cb1126-8c51-4557-9576-8ff091a4dbe3'],
    );
    MobileAds.instance.updateRequestConfiguration(configuration);

    Get.log('All services started...');
  } catch (e) {
    Get.log('Error initializing services: $e');
  }
}

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await initServices();
    Constant.deepLink = await handleDeeplinkThroughFirebase();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]).then((_) {
      runApp(const MyApp());
    });
  } catch (e) {
    Get.log('Fatal error during app initialization: $e');
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Failed to initialize app: $e'),
        ),
      ),
    ));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          initialRoute: Routes.splash,
          initialBinding: ServiceBinding(),
          getPages: Routes.appPages,
          locale: const Locale('en', 'IN'),
          builder: (context, child) => child!,
          navigatorKey: Get.key,
          // onInit: () {
          //   _initializeDeepLinkHandling(appLinksService);
          // },
        );
      },
    );
  }
}

Future<String?> handleDeeplinkThroughFirebase() async {
  String? initialDeepLink;
  try {
    Get.log('Checking for notification launch details...');

    // Check for local notification launch
    final NotificationAppLaunchDetails? notificationAppLaunchDetails =
        await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();

    if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
      initialDeepLink =
          notificationAppLaunchDetails!.notificationResponse?.payload;
      Get.log(
          'App launched via local notification with payload: $initialDeepLink');
    }

    // Check for Firebase notification launch
    if (initialDeepLink == null) {
      RemoteMessage? initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        Get.log('App launched via Firebase notification');
        Get.log('Firebase notification data: ${initialMessage.data}');

        // Check for deepLink in notification data
        if (initialMessage.data.containsKey('deepLink')) {
          initialDeepLink = initialMessage.data['deepLink'];
          Get.log('Found deepLink in Firebase notification: $initialDeepLink');
        }

        // Alternative: Check for link in notification data
        if (initialDeepLink == null &&
            initialMessage.data.containsKey('link')) {
          initialDeepLink = initialMessage.data['link'];
          Get.log('Found link in Firebase notification: $initialDeepLink');
        }

        // Alternative: Build deep link from notification data
        if (initialDeepLink == null) {
          initialDeepLink =
              _buildDeepLinkFromNotificationData(initialMessage.data);
          if (initialDeepLink != null) {
            Get.log('Built deep link from notification data: $initialDeepLink');
          }
        }
      }
    }

    if (initialDeepLink != null) {
      Get.log('Initial deep link found: $initialDeepLink');
    } else {
      initialDeepLink = (await AppLinksService().getInitialLink()).toString();
      Get.log('No initial deep link found');
    }

    return initialDeepLink;
  } catch (e) {
    Get.log('Error checking notification launch details: $e');
    return null;
  }
}

String? _buildDeepLinkFromNotificationData(Map<String, dynamic> data) {
  // Build deep link based on notification data structure
  try {
    if (data.containsKey('type') && data.containsKey('id')) {
      final type = data['type'];
      final id = data['id'];

      switch (type) {
        case 'product':
          return 'dukanwalaa://app/product/$id';
        case 'category':
          return 'dukanwalaa://app/category/$id';
        case 'order':
          return 'dukanwalaa://app/order/$id';
        case 'banner':
          return 'dukanwalaa://app/banner/$id';
        case 'search':
          final query = data['query'] ?? '';
          return 'dukanwalaa://app/search?query=$query';
        default:
          return null;
      }
    }

    // Handle other notification data structures
    if (data.containsKey('productId')) {
      return 'dukanwalaa://app/product/${data['productId']}';
    }

    if (data.containsKey('categoryId')) {
      return 'dukanwalaa://app/category/${data['categoryId']}';
    }

    if (data.containsKey('orderId')) {
      return 'dukanwalaa://app/order/${data['orderId']}';
    }

    return null;
  } catch (e) {
    Get.log('Error building deep link from notification data: $e');
    return null;
  }
}
