import 'package:get/get.dart';
import 'package:vendor/controller/home.dart';

class HomeBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController());
  }
}
