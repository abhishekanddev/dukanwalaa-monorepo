import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukannwalaa/binding/splash.dart';
import 'package:dukannwalaa/firebase_options.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

Future<void> initServices() async {
  Get.log('starting services ...');
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings =
  const Settings(persistenceEnabled: true);
  Get.log('All services started...');
}

void main() async {
  await initServices();
  runApp(ResponsiveSizer(
      builder: (p0, p1, p2) => GetMaterialApp(
          debugShowCheckedModeBanner: false,
          initialRoute: Routes.splash,
          initialBinding: SplashBinding(),
          getPages: Routes.appPages,
          locale: const Locale('en', 'IN'),
          builder: (context, child) {
            return child!;
          })));
}
