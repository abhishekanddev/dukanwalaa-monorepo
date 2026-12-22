import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/customer.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/in_app_update.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class Splash extends StatelessWidget {
  Splash({super.key});

  final cacheManager = CacheManager();

  @override
  Widget build(BuildContext context) {
    Future.delayed(
      const Duration(seconds: 1),
      () async {
        await checkForUpdate();
        Customer? customer = cacheManager.readUser();

        if (customer != null) {
          UserConstant.customer = customer;
          Vendor? vendor = cacheManager.readVendor();
          if (vendor != null) {
            UserConstant.currentVendor = vendor;
          }
          toCustomerDashboard(customer);
        } else {
          Get.offAndToNamed(Routes.login);
        }
      },
    );

    return Scaffold(
      backgroundColor: MyColor.green5A,
      body: Stack(
        children: [
          Center(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Hero(
                  tag: 'ImageHero',
                  child: loadSvgAsset(
                      fileName: 'dw_logo_yellow',
                      height: 15.h,
                      subFolder: 'logo')),
            ],
          )),
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: FutureBuilder<String?>(
              future: getVersionNumber(),
              builder: (context, snapshot) => Center(
                  child: regularDynamic('v ${snapshot.data}', textSize: 14.sp)),
            ),
          )
        ],
      ),
    );
  }

  toCustomerDashboard(Customer customer) async {
    Customer? res = await CustomerService.getCustomer();
    if (res == null) return;
    Get.offNamed(Routes.dashboard);
  }
}

Future<String?> getVersionNumber() async {
  PackageInfo packageInfo = await PackageInfo.fromPlatform();
  return packageInfo.version;
}
