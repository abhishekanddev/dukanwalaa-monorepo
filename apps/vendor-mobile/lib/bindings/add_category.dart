import 'package:get/get.dart';
import 'package:vendor/controller/add_category.dart';

class AddCategoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddCategoryController());
  }
}
