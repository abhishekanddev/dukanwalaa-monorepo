import 'package:get/get.dart';

class DeleteUserDataController extends GetxController {
  RxBool isAccountDeleted = false.obs;

  @override
  void onInit() {
    super.onInit();
    var argument = Get.arguments;
    isAccountDeleted.value = argument?['isAccountDeleted'] ?? false;
  }

  deleteAccountRequest() async {
    isAccountDeleted.value = true;
  }
}
