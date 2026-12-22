import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/account.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/alert_box.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/url_launcher.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class Account extends GetView<AccountController> {
  const Account({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColor.white,
      resizeToAvoidBottomInset: true,
      appBar: appBar('Profile'),
      body: SafeArea(
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 5.w),
          child: GetBuilder<AccountController>(builder: (context) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  boldDynamic('Your Account', textSize: 18.sp),
                  SizedBox(height: 2.h),
                  mediumDynamic('+91-${controller.user.mobile ?? ''}',
                      textSize: 15.sp, textColor: MyColor.grey5C),
                  mediumDynamic(controller.user.displayName ?? '',
                      textSize: 14.sp, textColor: MyColor.grey5C),
                  mediumDynamic(controller.user.email ?? '',
                      textSize: 14.sp, textColor: MyColor.grey5C),
                  SizedBox(
                    height: 3.h,
                  ),
                  mediumDynamic('YOUR INFORMATION',
                      textColor: MyColor.greyCa, textSize: 14.sp),
                  SizedBox(
                    height: 1.h,
                  ),
                  _accountRow('Your orders', () {
                    Get.toNamed(Routes.order);
                  }, 'ic_document'),
                  _accountRow('Edit Profile', () {
                    Get.toNamed(Routes.editAccount)?.then(
                      (value) => controller.onInit(),
                    );
                  }, 'ic_avtar'),
                  SizedBox(
                    height: 3.h,
                  ),
                  mediumDynamic('OTHER INFORMATION',
                      textColor: MyColor.greyCa, textSize: 14.sp),
                  SizedBox(
                    height: 1.h,
                  ),
                  _accountRow('Share the app', () {
                    shareText(
                        'I found this amazing for delivering grocery directly to your home \nPlease download Dukanwalaa App from play Store\nhttps://play.google.com/store/apps/details?id=com.dukanwalaa.customer');
                  }, 'ic_share'),
                  // _accountRow('Change Location', () {Get.toNamed(Routes.selectVendor);}, 'ic_share'),
                  _accountRow('Rate Us', () {
                    UrlLauncher.openUrl(
                        'https://play.google.com/store/apps/details?id=com.dukanwalaa.customer');
                  }, 'ic_share'),
                  _accountRow('Account Policy', () {
                    UrlLauncher.openUrl(
                        'https://dukanwalaa.com/security/privacy-policy');
                  }, 'ic_privacy_policy'),
                  _accountRow('Contact Us', () {
                    Get.toNamed(Routes.contactUs);
                    // UrlLauncher.openUrl('https://dukanwalaa.com/contact-us');
                  }, 'ic_safety'),
                  // _accountRow('About us', () {
                  //   UrlLauncher.openUrl('https://dukanwalaa.com/about-us');
                  // }, 'ic_safety'),
                  // _accountRow('Delete account', () {
                  //   Get.toNamed(Routes.deleteUserData);
                  // }, 'ic_delete'),
                  _accountRow('Log out', () {
                    alertBoxConfirmation(
                        title: 'Logout',
                        yes: () {
                          logout();
                        });
                  }, 'ic_exit'),
                  SizedBox(
                    height: 2.h,
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  _accountRow(name, onClick, fileName) => Container(
        margin: EdgeInsets.only(top: 1.w),
        child: InkWell(
          onTap: onClick,
          child: Container(
            padding: EdgeInsets.all(2.w),
            child: Row(
              children: [
                Container(
                  width: 8.w,
                  height: 8.w,
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                      color: MyColor.greyF9,
                      borderRadius: BorderRadius.circular(5.w)),
                  child:
                      loadSvgAsset(fileName: fileName, width: 3.w, height: 3.w),
                ),
                SizedBox(
                  width: 3.w,
                ),
                mediumDynamic(name,
                    textSize: 15.sp, textColor: MyColor.black36),
              ],
            ),
          ),
        ),
      );
}
