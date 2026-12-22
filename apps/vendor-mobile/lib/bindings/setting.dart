import 'package:get/get.dart';
import 'package:vendor/controller/setting.dart';

class SettingBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SettingController());
  }
}
