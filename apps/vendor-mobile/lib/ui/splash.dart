import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/routes/routes.dart';
import 'package:vendor/services/product.dart';
import 'package:vendor/services/user.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/custom_image_widgets.dart';

class Splash extends StatelessWidget {
  const Splash({super.key});

  @override
  Widget build(BuildContext context) {
    Future.delayed(
      const Duration(seconds: 1),
      () async {
        var cacheManager = CacheManager();
        if (cacheManager.hasData(CacheManager.vendorId)) {
          UserService.getVendor();
          //to save category in cache
          ProductService.getCategories(isForced: true);
          Get.offNamed(Routes.dashboard);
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
}

Future<String?> getVersionNumber() async {
  PackageInfo packageInfo = await PackageInfo.fromPlatform();
  return packageInfo.version;
}
