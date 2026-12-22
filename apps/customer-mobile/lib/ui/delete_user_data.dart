import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/delete_user_data.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class DeleteUserData extends GetView<DeleteUserDataController> {
  const DeleteUserData({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(Strings.deleteAccount, backArrow: false),
      body: SafeArea(
          child: Container(
        padding: EdgeInsets.symmetric(horizontal: 2.h, vertical: 2.h),
        margin: EdgeInsets.symmetric(horizontal: 2.h, vertical: 2.h),
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            loadSvgAsset(
                fileName: 'dw_logo_yellow',
                height: 8.h,
                width: 8.h,
                subFolder: 'logo'),
            SizedBox(height: 2.h),
            // mediumDynamic(Strings.deleteAccount, textSize: 18.sp),
            SizedBox(height: 2.h),
            deleteView(),
            Obx(() => Visibility(
                visible: controller.isAccountDeleted.value,
                child: Column(
                  children: [
                    regularDynamic(
                        'We have received your account deletion request, We will delete your account within 90 days',
                        textAlign: TextAlign.center),
                    SizedBox(height: 3.h),
                    flatButtonMedium(
                        Strings.ok,
                        fontSize: 17.sp,
                        height: 5.h,
                        width: 40.w,
                        borderRadius: 1.w,
                        () => {logout(), Get.offAllNamed(Routes.login)}),
                  ],
                ))),
          ],
        ),
      )),
    );
  }

  deleteView() {
    return Obx(
      () => Visibility(
        visible: controller.isAccountDeleted.value == false,
        child: Column(
          children: [
            regularDynamic('Are you sure ?', textSize: 16.sp),
            SizedBox(height: 5.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                flatButtonMedium(
                    Strings.cancel,
                    fontSize: 15.sp,
                    height: 4.5.h,
                    bgColor: MyColor.white,
                    borderColor: MyColor.black,
                    textColor: MyColor.black,
                    borderRadius: 1.w,
                    () => {Get.back()}),
                flatButtonMedium(
                    Strings.submit,
                    fontSize: 15.sp,
                    height: 4.5.h,
                    borderRadius: 1.w,
                    () => {controller.deleteAccountRequest()}),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
