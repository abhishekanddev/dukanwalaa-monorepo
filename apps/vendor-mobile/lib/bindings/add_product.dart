import 'package:get/get.dart';
import 'package:vendor/controller/add_product.dart';

class AddProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddProductController());
  }
}
