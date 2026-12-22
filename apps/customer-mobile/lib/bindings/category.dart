import 'package:get/get.dart';
import 'package:dukannwalaa/controller/category.dart';

class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => CategoryController(),
    );
  }
}
