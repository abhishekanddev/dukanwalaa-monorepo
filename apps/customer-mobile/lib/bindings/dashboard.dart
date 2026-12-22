import 'package:dukannwalaa/controller/dashboard.dart';
import 'package:dukannwalaa/controller/select_address.dart';
import 'package:get/get.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DashboardController());
    Get.lazyPut(() => SelectAddressController());
  }
}
