import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/text_fields.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/login.dart';
import 'package:dukannwalaa/utility/customImageWidgets.dart';
import 'package:dukannwalaa/utility/delayed_animation.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:dukannwalaa/utility/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class Login extends GetView<LoginController> {
  const Login({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: MyColor.yellowGradient),
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      height: 15.h,
                    ),
                    Hero(
                        tag: 'ImageHero',
                        child: loadSvgAsset(
                            fileName: 'dw_logo_yellow',
                            height: 15.h,
                            subFolder: 'logo')),
                    SizedBox(
                      height: 3.h,
                    ),
                    Obx(() => Visibility(
                        visible: controller.isLoading.value,
                        child: loadingScreen())),
                    mobileNumberView(),
                    otpView(),
                  ],
                ),
              ),
            ),
            Positioned(
                left: 0,
                right: 0,
                bottom: 10,
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      regularDynamic('By continuing, you are agree to our ',
                          textSize: 13.5.sp),
                      InkWell(
                        onTap: () async{
                          await UrlLauncher.openUrl(
                              'https://dukanwalaa.com/security/terms-condition');
                        },
                        child: regularDynamic('Terms of service',
                            textSize: 13.5.sp, textColor: MyColor.blueD7),
                      ),
                      regularDynamic(' & ', textSize: 13.5.sp),
                      InkWell(
                        onTap: () async{
                          await UrlLauncher.openUrl(
                              'https://dukanwalaa.com/security/privacy-policy');
                        },
                        child: regularDynamic('Privacy Policy.',
                            textSize: 13.5.sp, textColor: MyColor.blueD7),
                      ),
                    ],
                  ),
                ))
          ],
        ),
      ),
    );
  }

  Widget mobileNumberView() {
    return Obx(
          () => Visibility(
        visible: controller.isOtpSent.value == false &&
            controller.isLoading.value == false,
        child: Column(
          children: [
            DelayedAnimation(
                delay: 500,
                child: mediumDynamic(Strings().welcome,
                    textColor: MyColor.black, textSize: 22.sp)),
            SizedBox(
              height: 10.h,
            ),
            mediumDynamic(Strings().loginOrSignup,
                textColor: MyColor.black, textSize: 16.sp),
            SizedBox(
              height: 2.h,
            ),
            Container(
                height: 10.h,
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: phoneNumberTextField(
                  fontSize: 15.sp,
                    textController: controller.mobileTextController,
                    onSubmit: (e) {
                      controller.sendOtp();
                    },
                    onChange: (e) {})),
            SizedBox(
              height: 2.h,
            ),
            flatButtonMedium(
                Strings().continue1,
                fontSize: 16.sp,
                width: 30.w,
                height: 8.h,
                bgColor: MyColor.green3C,
                textColor: MyColor.white,
                borderRadius: 2.w,
                    () async => {controller.sendOtp()}),
          ],
        ),
      ),
    );
  }

  Widget otpView() {
    return Obx(
          () => Visibility(
        visible:
        controller.isOtpSent.value && controller.isLoading.value == false,
        child: Column(
          children: [
            mediumDynamic('We have sent a verification code to',
                textAlign: TextAlign.center,
                textColor: MyColor.black1B,
                textSize: 16.sp),
            InkWell(
              onTap: () {
                controller.isOtpSent.value = false;
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  mediumDynamic('+91 ${controller.mobileTextController.text}',
                      textAlign: TextAlign.center,
                      textColor: MyColor.black1B,
                      textSize: 17.sp),
                  mediumDynamic('change number',
                      textAlign: TextAlign.center,
                      textColor: MyColor.blueD7,
                      decoration: TextDecoration.underline,
                      textSize: 16.sp),
                ],
              ),
            ),
            SizedBox(
              height: 8.h,
            ),
            SizedBox(
                height: 8.h,
                width: 30.w,
                child: otpTextField(
                    textController: controller.otpTextController,
                    onChange: (e) {},
                    onSubmit: (e) {
                      controller.verifyOtp();
                    })),
            SizedBox(
              height: 3.h,
            ),
            flatButtonMedium(
                'Submit',
                fontSize: 18.sp,
                width: 30.w,
                height: 5.5.h,
                bgColor: MyColor.green3C,
                textColor: MyColor.white,
                borderRadius: 2.w,
                    () async => {controller.verifyOtp()}),
          ],
        ),
      ),
    );
  }
}
