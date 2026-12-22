import 'package:dukannwalaa/controller/edit_account.dart';
import 'package:get/get.dart';

class EditAccountBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => EditAccountController());
  }
}
