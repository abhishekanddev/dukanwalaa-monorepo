import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/controller/otp.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:sms_autofill/sms_autofill.dart';

class Otp extends GetView<OtpController> {
  Otp({super.key});

  final _focusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    _focusNode.requestFocus();

    // Set system UI overlay style for a cleaner look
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
            // Main content
            Column(
              children: [
                // App bar with back button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Get.back();
                        },
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: MyColor.green3E,
                            size: 5.w,
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      mediumDynamic("Verification",
                          textColor: MyColor.black, textSize: 18.sp),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: Column(
                        children: [
                          SizedBox(height: 5.h),

                          // OTP verification illustration
                          Container(
                            height: 15.h,
                            width: 40.w,
                            decoration: BoxDecoration(
                              color: MyColor.greenB2.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.sms_rounded,
                                color: MyColor.green3E,
                                size: 10.w,
                              ),
                            ),
                          ),

                          SizedBox(height: 3.h),

                          // OTP instructions with animation
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 800),
                            builder: (context, value, child) {
                              return Opacity(
                                opacity: value,
                                child: Transform.translate(
                                  offset: Offset(0, 20 * (1 - value)),
                                  child: child,
                                ),
                              );
                            },
                            child: Column(
                              children: [
                                mediumDynamic("OTP Verification",
                                    textColor: MyColor.black, textSize: 20.sp),
                                SizedBox(height: 1.h),
                                regularDynamic(
                                  'Please enter the 6-digit code sent to',
                                  textColor: MyColor.black.withOpacity(0.7),
                                  textSize: 14.sp,
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 0.5.h),
                                mediumDynamic(
                                  '+91 ${controller.mobileNumber}',
                                  textColor: MyColor.black,
                                  textSize: 16.sp,
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 1.h),
                                InkWell(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    Get.back();
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.edit,
                                        color: MyColor.green3E,
                                        size: 4.w,
                                      ),
                                      SizedBox(width: 1.w),
                                      regularDynamic(
                                        'Change Number',
                                        textColor: MyColor.green3E,
                                        textSize: 14.sp,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 4.h),

                          // OTP input field
                          Obx(() => AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 2.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                  border: controller.errorMsg.value.isNotEmpty
                                      ? Border.all(
                                          color: Colors.red.shade300, width: 1)
                                      : null,
                                ),
                                child: Column(
                                  children: [
                                    PinFieldAutoFill(
                                      controller: controller.otpController,
                                      focusNode: _focusNode,
                                      currentCode: controller.otpCode.value,
                                      onCodeSubmitted: (code) {
                                        controller.otpCode.value =
                                            code.toString();
                                        _verifyOtp(code);
                                      },
                                      onCodeChanged: (code) {
                                        controller.otpCode.value =
                                            code.toString();
                                        controller.errorMsg.value = '';
                                        if (code.toString().length == 6) {
                                          _verifyOtp(code.toString());
                                        }
                                      },
                                      codeLength: 6,
                                      autoFocus: true,
                                      cursor: Cursor(
                                        color: MyColor.green616,
                                        height: 20,
                                        width: 2,
                                      ),
                                      decoration: BoxLooseDecoration(
                                        strokeColorBuilder: FixedColorBuilder(
                                          controller.errorMsg.value.isNotEmpty
                                              ? Colors.red.shade300
                                              : MyColor.green616
                                                  .withOpacity(0.5),
                                        ),
                                        bgColorBuilder: const FixedColorBuilder(
                                          Colors.white,
                                        ),
                                        strokeWidth: 1,
                                        gapSpace: 10,
                                        radius: const Radius.circular(8),
                                      ),
                                    ),
                                    if (controller.errorMsg.value.isNotEmpty)
                                      Padding(
                                        padding: EdgeInsets.only(top: 2.h),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 3.w,
                                            vertical: 1.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.red.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color: Colors.red.shade200,
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.error_outline,
                                                color: Colors.red.shade700,
                                                size: 5.w,
                                              ),
                                              SizedBox(width: 2.w),
                                              Expanded(
                                                child: regularDynamic(
                                                  controller.errorMsg.value,
                                                  textColor:
                                                      Colors.red.shade700,
                                                  textSize: 14.sp,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              )),

                          SizedBox(height: 3.h),

                          // Verify button
                          Obx(() => AnimatedOpacity(
                                opacity: controller.otpCode.value.length == 6
                                    ? 1.0
                                    : 0.5,
                                duration: const Duration(milliseconds: 300),
                                child: SizedBox(
                                  width: 80.w,
                                  height: 6.h,
                                  child: ElevatedButton(
                                    onPressed: controller.isLoading.value ||
                                            controller.otpCode.value.length != 6
                                        ? null
                                        : () => _verifyOtp(
                                            controller.otpCode.value),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: MyColor.greenB2,
                                      foregroundColor: MyColor.green3E,
                                      disabledBackgroundColor:
                                          MyColor.greenB2.withOpacity(0.5),
                                      disabledForegroundColor:
                                          MyColor.green3E.withOpacity(0.7),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: controller.isLoading.value
                                        ? Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const SizedBox(
                                                height: 20,
                                                width: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                              Color>(
                                                          MyColor.green3E),
                                                ),
                                              ),
                                              SizedBox(width: 2.w),
                                              mediumDynamic("Verifying...",
                                                  textColor: MyColor.green3E,
                                                  textSize: 16.sp),
                                            ],
                                          )
                                        : mediumDynamic("Verify OTP",
                                            textColor: MyColor.green3E,
                                            textSize: 16.sp),
                                  ),
                                ),
                              )),

                          SizedBox(height: 3.h),

                          // Resend OTP section
                          Obx(() => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 5.w,
                                  vertical: 2.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: MyColor.greenB2.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    regularDynamic(
                                      "Didn't receive the OTP?",
                                      textColor: MyColor.black.withOpacity(0.7),
                                      textSize: 14.sp,
                                    ),
                                    SizedBox(height: 1.h),
                                    controller.isResendOtpButtonVisible.value
                                        ? TextButton(
                                            onPressed: () {
                                              HapticFeedback.lightImpact();
                                              controller.reSendOtp();
                                            },
                                            style: TextButton.styleFrom(
                                              backgroundColor: MyColor.greenB2
                                                  .withOpacity(0.1),
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 4.w,
                                                vertical: 1.h,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.refresh,
                                                  color: MyColor.green3E,
                                                  size: 4.w,
                                                ),
                                                SizedBox(width: 1.w),
                                                mediumDynamic(
                                                  "Resend OTP",
                                                  textColor: MyColor.green3E,
                                                  textSize: 14.sp,
                                                ),
                                              ],
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Container(
                                                padding: EdgeInsets.all(2.w),
                                                decoration: BoxDecoration(
                                                  color: MyColor.greenB2
                                                      .withOpacity(0.1),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: mediumDynamic(
                                                  "${controller.timerSeconds.value}",
                                                  textColor: MyColor.green3E,
                                                  textSize: 14.sp,
                                                ),
                                              ),
                                              SizedBox(width: 2.w),
                                              regularDynamic(
                                                "Wait before resending",
                                                textColor: MyColor.black
                                                    .withOpacity(0.7),
                                                textSize: 14.sp,
                                              ),
                                            ],
                                          ),
                                    SizedBox(height: 1.h),
                                    regularDynamic(
                                      "Resend attempts: ${controller.resendCount.value}/2",
                                      textColor: MyColor.black.withOpacity(0.5),
                                      textSize: 12.sp,
                                    ),
                                  ],
                                ),
                              )),

                          SizedBox(height: 5.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Loading overlay
            Obx(() => Visibility(
                  visible: controller.isLoading.value,
                  child: Container(
                    color: Colors.black.withOpacity(0.3),
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.all(5.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  MyColor.green3E),
                            ),
                            SizedBox(height: 2.h),
                            mediumDynamic(
                              "Verifying OTP...",
                              textColor: MyColor.black,
                              textSize: 16.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // Handle OTP verification with haptic feedback
  void _verifyOtp(String otp) {
    if (otp.length != 6) {
      controller.errorMsg.value = "Please enter a valid 6-digit OTP";
      return;
    }

    // Show haptic feedback
    HapticFeedback.lightImpact();

    // Verify OTP
    controller.verifyOTP(otp);
  }
}
