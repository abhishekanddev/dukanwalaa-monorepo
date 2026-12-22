import 'package:dukannwalaa/controller/order.dart';
import 'package:get/get.dart';

class OrderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => OrderController(),
    );
  }
}
