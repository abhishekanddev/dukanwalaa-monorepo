import 'package:dukannwalaa/controller/cart.dart';
import 'package:dukannwalaa/controller/dashboard.dart';
import 'package:dukannwalaa/controller/order.dart';
import 'package:dukannwalaa/controller/product.dart';
import 'package:dukannwalaa/controller/select_address.dart';
import 'package:dukannwalaa/services/app_links_service.dart';
import 'package:get/get.dart';

OrderController getOrderController() {
  try {
    return Get.find<OrderController>();
  } catch (e) {
    return Get.put(OrderController());
  }
}

DashboardController getDashboardController() {
  try {
    return Get.find<DashboardController>();
  } catch (e) {
    return Get.put(DashboardController());
  }
}

ProductController getProductController() {
  try {
    return Get.find<ProductController>();
  } catch (e) {
    return Get.put(ProductController());
  }
}

SelectAddressController getSelectVendorController() {
  try {
    return Get.find<SelectAddressController>();
  } catch (e) {
    return Get.put(SelectAddressController());
  }
}

AppLinksService getAppLinksService() {
  try {
    return Get.find<AppLinksService>();
  } catch (e) {
    return Get.put(AppLinksService());
  }
}

CartController getCartController() {
  try {
    return Get.find<CartController>();
  } catch (e) {
    return Get.put(CartController());
  }
}
