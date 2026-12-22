import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthMiddleware extends GetMiddleware {
  static AuthMiddleware get to => Get.find();

  @override
  int? get priority => 0;

  @override
  RouteSettings? redirect(String? route) {
    // var cacheManager = CacheManager();
    // if (cacheManager.hasData(CacheManager.customerId)) {
    //   return const RouteSettings(name: Routes.dashboard);
    // } else {
    return null;
    // }
  }
}
