import 'package:get/get.dart';
import 'package:vendor/controller/add_dashboard_products.dart';
import 'package:vendor/controller/add_product.dart';

class AddDashboardProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddDashboardProductController());
  }
}
