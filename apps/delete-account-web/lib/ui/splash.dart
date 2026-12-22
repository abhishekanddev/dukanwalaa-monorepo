import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/customImageWidgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class Splash extends StatelessWidget {
  const Splash({super.key});

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () {
      Get.offAndToNamed(Routes.login);
    });
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: MyColor.yellowGradient),
        child: Center(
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
      ),
    );
  }
}
