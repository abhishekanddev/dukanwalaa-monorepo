import 'package:get/get.dart';
import 'package:vendor/controller/product.dart';

class ProductBindings extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => ProductController());
  }

}