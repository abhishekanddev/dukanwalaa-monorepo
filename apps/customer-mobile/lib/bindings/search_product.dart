import 'package:dukannwalaa/controller/search_product.dart';
import 'package:get/get.dart';

class SearchProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => SearchProductController(),
    );
  }
}
