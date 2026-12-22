import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/controller/setting.dart';
import 'package:vendor/model/vendor.dart';
import 'package:vendor/services/user.dart';
import 'package:vendor/ui/home.dart';
import 'package:vendor/ui/order.dart';
import 'package:vendor/ui/product.dart';
import 'package:vendor/ui/setting.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/in_app_update.dart';
import 'package:vendor/utils/utility.dart';

class DashboardController extends GetxController {
  late Vendor vendor;

  var isRefreshing = false.obs;
  var hasError = false.obs;

  int currentIndex = 0;

  DateTime? currentBackPressTime;

  // Data for the navigation items
  final List<Map<String, dynamic>> navItems = [
    {'icon': Icons.home, 'label': 'Home'},
    {'icon': Icons.shopping_bag, 'label': 'Product'},
    {'icon': Icons.list_alt, 'label': 'Orders'},
    {'icon': Icons.settings, 'label': 'Setting'},
  ];

  // List of widgets to display for each tab
  final List<Widget> pages = [
    const Center(child: Home()),
    const Center(child: Product()),
    const Center(child: Order()),
    const Center(child: Setting()),
  ];

  @override
  void onInit() async {
    super.onInit();
    try {
      currentBackPressTime = null;
      vendor = CacheManager().readVendor()!;

      await checkForUpdate();
    } catch (e) {
      kPrint('Error in onInit: $e');
      hasError.value = true;
      update();
    }
  }

  Future<bool> onWillPop() {
    DateTime now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
      currentBackPressTime = now;
      showSnackBar('Tap back again to leave');
      return Future.value(false);
    }
    SystemNavigator.pop();
    return Future.value(true);
  }

  updateVendorData() async {
    vendor = await UserService.getVendor(forceRefresh: true);
    SettingController settingController = Get.find();
    settingController.vendor.value = vendor;
  }
}
