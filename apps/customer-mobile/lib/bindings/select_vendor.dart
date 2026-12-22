import 'package:dukannwalaa/controller/select_address.dart';
import 'package:get/get.dart';

class SelectVendorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SelectAddressController());
  }
}
