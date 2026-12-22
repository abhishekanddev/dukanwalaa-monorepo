import 'package:get/get.dart';
import 'package:vendor/model/vendor.dart';
import 'package:vendor/services/user.dart';
import 'package:vendor/utils/cache_manager.dart';

class SettingController extends GetxController {
  var vendor = Vendor().obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    vendor.value = await UserService.getVendor();
    vendor.refresh();
  }
}
