import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/bindings/service_binding.dart';
import 'package:vendor/firebase_options.dart';
import 'package:vendor/routes/routes.dart';
import 'package:vendor/services/app_links_service.dart'; // Import AppLinksService
import 'package:vendor/services/notification/notification.dart';

Future<void> initServices() async {
  Get.log('starting services ...');
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await Firebase.initializeApp(
      name: 'Dukanwalaa', options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: true);
  await NotificationService().initialiseNotificationService();
  Get.put(AppLinksService()); // Register AppLinksService
  Get.log('All services started...');
}

void main() async {
  await initServices();

  // Lock device orientation to portrait only
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    runApp(ResponsiveSizer(
      builder: (p0, p1, p2) => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: Routes.splash,
        initialBinding: ServiceBinding(),
        getPages: Routes.appPages,
        locale: const Locale('en', 'IN'),
        builder: (context, child) => child!,
      ),
    ));
  });


}
