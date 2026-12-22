import 'package:get/get.dart';
import 'package:vendor/controller/order.dart';

class OrderBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OrderController());
  }

}