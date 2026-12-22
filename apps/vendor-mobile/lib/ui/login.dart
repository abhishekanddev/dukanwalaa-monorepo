import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/buttons.dart';
import 'package:vendor/common/widgets/text_fields.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/controller/login.dart';
import 'package:vendor/utils/rich_text.dart';
import 'package:vendor/utils/strings.dart';
import 'package:vendor/utils/url_launcher.dart';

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
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: SizedBox(
            height: 100.h,
            child: Column(
              children: [
                // Top Section with Logo and Welcome Text


                // Bottom Section with Login Options
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        Spacer(),

                        // Google Sign-In Card
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 1400),
                          builder: (context, value, child) {
                            return Transform.translate(
                              offset: Offset(0, 50 * (1 - value)),
                              child: Opacity(
                                opacity: value,
                                child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 20,
                                        spreadRadius: 0,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(4.w),
                                    child:Column(
                                      children: [
                                        Text(
                                          "Sign in with your account",
                                          style: TextStyle(
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF1F2937),
                                          ),
                                        ),
                                        
                                        SizedBox(height: 3.h),
                                        
                                        // Google Sign-In Button
                                        Obx(() => AnimatedContainer(
                                          duration: const Duration(milliseconds: 300),
                                          width: double.infinity,
                                          height: 6.h,
                                          child: ElevatedButton(
                                            onPressed: controller.isGoogleLoading.value
                                                ? null
                                                : () => controller.signInWithGoogle(),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.white,
                                              foregroundColor: const Color(0xFF374151),
                                              disabledBackgroundColor: Colors.grey.shade100,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(16),
                                                side: BorderSide(
                                                  color: Colors.grey.shade200,
                                                  width: 1.5,
                                                ),
                                              ),
                                            ),
                                            child: controller.isGoogleLoading.value
                                                ? Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      const SizedBox(
                                                        height: 20,
                                                        width: 20,
                                                        child: CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          valueColor: AlwaysStoppedAnimation<Color>(
                                                            MyColor.greenB2,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width: 3.w),
                                                      Text(
                                                        "Signing in...",
                                                        style: TextStyle(
                                                          fontSize: 16.sp,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                : Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      // Google Icon
                                                      SizedBox(
                                                        height: 24,
                                                        width: 24,
                                                        child: Image.network(
                                                          'https://developers.google.com/identity/images/g-logo.png',
                                                          errorBuilder: (context, error, stackTrace) {
                                                            return Container(
                                                              decoration: BoxDecoration(
                                                                gradient: const LinearGradient(
                                                                  colors: [
                                                                    Color(0xFF4285F4),
                                                                    Color(0xFF34A853),
                                                                    Color(0xFFFBBC05),
                                                                    Color(0xFFEA4335),
                                                                  ],
                                                                ),
                                                                borderRadius: BorderRadius.circular(4),
                                                              ),
                                                              child: const Center(
                                                                child: Text(
                                                                  'G',
                                                                  style: TextStyle(
                                                                    color: Colors.white,
                                                                    fontWeight: FontWeight.bold,
                                                                    fontSize: 14,
                                                                  ),
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                SizedBox(width: 3.w),
                                                      Text(
                                                        "Continue with Google",
                                                        style: TextStyle(
                                                          fontSize: 16.sp,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                          ),
                                        )),
                                        
                                        SizedBox(height: 2.h),
                                        
                                        // Security Note
                                        Container(
                                          padding: EdgeInsets.all(3.w),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF0F9FF),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: const Color(0xFFBAE6FD),
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.security,
                                                color: const Color(0xFF0369A1),
                                                size: 5.w,
                                              ),
                                              SizedBox(width: 3.w),
                                              Expanded(
                                                child: Text(
                                                  "Your data is secure and encrypted",
                                                  style: TextStyle(
                                                    fontSize: 14.sp,
                                                    color: const Color(0xFF0369A1),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        Spacer(),
                        // Footer with Terms and Privacy
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 1600),
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Column(
                                children: [
                                  // Help Text
                                  Text(
                                    "Need help?",
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: const Color(0xFF6B7280),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  
                                  SizedBox(height: 1.h),
                                  
                                  // Contact Support
                                  GestureDetector(
                                    onTap: () => UrlLauncher.openUrl("mailto:support@dukanwalaa.com"),
                                    child: Text(
                                      "Contact Support",
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: MyColor.greenB2,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                  
                                  SizedBox(height: 3.h),
                                  
                                  // Terms and Privacy
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                                    child: Center(
                                      child: RichTextUtil.buildRichText([
                                        TextData(
                                            text: 'By continuing, you agree to our ',
                                            style: regularTextStyle(
                                                fontSize: 13.sp, textColor: MyColor.black)),
                                        TextData(
                                            text: 'Terms of service',
                                            onTap: () async {
                                              await UrlLauncher.openUrl(
                                                  'https://dukanwalaa.com/security/terms-condition');
                                            },
                                            style: regularTextStyle(
                                                fontSize: 13.sp, textColor: MyColor.blueD7)),
                                        TextData(
                                            text: ' & ',
                                            style: regularTextStyle(
                                                fontSize: 13.sp, textColor: MyColor.black)),
                                        TextData(
                                            onTap: () async {
                                              await UrlLauncher.openUrl(
                                                  'https://dukanwalaa.com/security/privacy-policy');
                                            },
                                            text: 'Privacy Policy.',
                                            style: regularTextStyle(
                                                fontSize: 13.sp, textColor: MyColor.blueD7))
                                      ]),)
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        SizedBox(height: 2.h)
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}