import 'package:get/get.dart';
import 'package:vendor/controller/search_product.dart';

class SearchProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => SearchProductController(),
    );
  }
}
