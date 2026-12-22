import 'package:dukannwalaa/controller/delete_user_data.dart';
import 'package:get/get.dart';

class DeleteUserDataBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => DeleteUserDataController(),
    );
  }
}
