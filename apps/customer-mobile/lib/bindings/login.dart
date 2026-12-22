import 'package:dukannwalaa/controller/login.dart';
import 'package:get/get.dart';

class LoginBinding extends Bindings{
  @override
  void dependencies() {
   Get.lazyPut(() => LoginController());
  }

}