import 'package:dukannwalaa/controller/cart.dart';
import 'package:get/get.dart';

class CartBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => CartController(),
    );
  }
}
