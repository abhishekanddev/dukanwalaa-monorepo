import 'package:get/get.dart';
import 'package:vendor/controller/dashboard.dart';
import 'package:vendor/controller/order.dart';
import 'package:vendor/services/app_links_service.dart';

AppLinksService getAppLinksService() {
  try {
    return Get.find<AppLinksService>();
  } catch (e) {
    return Get.put(AppLinksService());
  }
}

DashboardController getDashboardController() {
  try {
    return Get.find<DashboardController>();
  } catch (e) {
    return Get.put(DashboardController());
  }
}

OrderController getOrderController() {
  try {
    return Get.find<OrderController>();
  } catch (e) {
    return Get.put(OrderController());
  }
}
