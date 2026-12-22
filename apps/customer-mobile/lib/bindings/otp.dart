import 'package:dukannwalaa/controller/otp.dart';
import 'package:get/get.dart';

class OtpBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => OtpController());
  }

}