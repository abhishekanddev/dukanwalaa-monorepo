import 'dart:ui';

import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/controller/login.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/rich_text.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:dukannwalaa/utility/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class Login extends GetView<LoginController> {
  const Login({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: MyColor.white,
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  // App logo
                  Container(
                    height: 40.w,
                    width: 40.w,
                    decoration: BoxDecoration(
                      color: MyColor.greenB2.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: loadSvgAsset(
                      fileName: 'app_logo_o_green',
                        subFolder: 'logo',
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  // Welcome text
                  Text(
                    Strings.welcome,
                    style: TextStyle(
                      fontSize: 25.sp,
                      fontWeight: FontWeight.bold,
                      color: MyColor.black,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    "Sign in to continue",
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: MyColor.black.withOpacity(0.7),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  // Note about mobile number
                  Text(
                    "We'll ask for your mobile number only if needed to complete your account.",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: MyColor.black.withOpacity(0.5),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 6.h),
                  // Google Sign-In button
                  Obx(() => Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 6.h,
                            child: ElevatedButton.icon(
                              onPressed: controller.isGoogleLoading.value
                                  ? null
                                  : () => controller.signInWithGoogle(),
                              icon: controller.isGoogleLoading.value
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                            Colors.white),
                                      ),
                                    )
                                  : const Icon(
                                      FontAwesomeIcons.google,
                                      color: Colors.white,
                                    ),
                              label: controller.isGoogleLoading.value
                                  ? Text(
                                      'Signing in...',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 16.sp),
                                    )
                                  : Text(
                                      'Continue with Google',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 16.sp),
                                    ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                            ),
                          ),
                          // Display Google sign-in error if any
                          if (controller.googleSignInError.value.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 2.h),
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(2.w),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.red.shade300),
                                ),
                                child: Text(
                                  controller.googleSignInError.value,
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 14.sp,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      )),
                  SizedBox(height: 1.5.h),
                  TextButton.icon(
                    onPressed: () => Get.offAllNamed(Routes.dashboard),
                    icon: const Icon(Icons.storefront_outlined,
                        color: Color(0xFF065F46)),
                    label: const Text(
                      'Browse Kachhauna Stores as Guest →',
                      style: TextStyle(
                        color: Color(0xFF065F46),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                ],
              ),
            ),
            // Terms and privacy policy footer
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 4.w),
                    decoration: BoxDecoration(
                      color: MyColor.blueFF.withOpacity(0.8),
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Center(
                      child: RichTextUtil.buildRichText([
                        TextData(
                            text: 'By continuing, you agree to our ',
                            style: TextStyle(
                                fontSize: 13.sp, color: MyColor.black)),
                        TextData(
                            text: 'Terms of service',
                            onTap: () async {
                              await UrlLauncher.openUrl(
                                  'https://dukanwalaa.com/security/terms-condition');
                            },
                            style: TextStyle(
                                fontSize: 13.sp, color: MyColor.blueD7)),
                        TextData(
                            text: ' & ',
                            style: TextStyle(
                                fontSize: 13.sp, color: MyColor.black)),
                        TextData(
                            onTap: () async {
                              await UrlLauncher.openUrl(
                                  'https://dukanwalaa.com/security/privacy-policy');
                            },
                            text: 'Privacy Policy.',
                            style: TextStyle(
                                fontSize: 13.sp, color: MyColor.blueD7))
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
