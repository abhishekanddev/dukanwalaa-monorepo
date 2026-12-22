import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/text_fields.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/login.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class LoginMobileInputScreen extends StatefulWidget {
  const LoginMobileInputScreen({super.key});

  @override
  State<LoginMobileInputScreen> createState() => _LoginMobileInputScreenState();
}

class _LoginMobileInputScreenState extends State<LoginMobileInputScreen> {
  late LoginController controller;
  
  @override
  void initState() {
    super.initState();
    // Try to find existing controller or create a new one if not found
    if (Get.isRegistered<LoginController>()) {
      controller = Get.find<LoginController>();
      // Reset the controller state with a new TextEditingController
      controller.resetMobileController();
    } else {
      controller = Get.put(LoginController());
    }
  }
  
  @override
  void dispose() {
    // We don't delete the controller here as it might be used elsewhere
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        // Show a dialog to confirm if the user wants to cancel the registration
        final bool shouldPop = await _showExitConfirmationDialog();
        if (shouldPop) {
          Get.back();
        }
      },
      child: Scaffold(
        backgroundColor: MyColor.white,
        appBar: AppBar(
          backgroundColor: MyColor.white,
          shadowColor: MyColor.white,
          surfaceTintColor: MyColor.green5A,
          elevation: 0,
          titleSpacing: 0.0,
          bottom: null,
          leading: IconButton(
            onPressed: _showExitConfirmationDialog,
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: MyColor.black,
            ),
          ),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 4.h),
                  const Icon(Icons.phone_android,
                      size: 60, color: MyColor.green3E),
                  SizedBox(height: 2.h),
                  boldDynamic(
                    Strings.addYourMobileNumber,
                    textSize: 22.sp,
                    textColor: MyColor.black,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 1.5.h),
                  regularDynamic(
                    Strings.mobileNumberDescription,
                    textSize: 14.sp,
                    textColor: MyColor.grey75,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4.h),
                  Obx(() => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: MyColor.greyF9,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: MyColor.black.withOpacity(0.04),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                          border: controller.mobileError.value.isNotEmpty
                              ? Border.all(color: MyColor.red49, width: 1.5)
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            regularDynamic(
                              Strings.mobileNumber,
                              textSize: 14.sp,
                              textColor: MyColor.black.withOpacity(0.7),
                            ),
                            SizedBox(height: 1.h),
                            phoneNumberTextField(
                              textController: controller.mobileTextController,
                              onChange: (value) =>
                                  controller.validateMobile(value),
                              errorText: controller.mobileError.value.isEmpty
                                  ? null
                                  : controller.mobileError.value,
                              borderRadius: 12,
                              borderColor: controller.mobileError.value.isEmpty
                                  ? MyColor.green3E.withOpacity(0.5)
                                  : MyColor.red49,
                              showError: false,
                            ),
                            if (controller.mobileError.value.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(top: 1.h),
                                child: regularDynamic(
                                  controller.mobileError.value,
                                  textSize: 14.sp,
                                  textColor: MyColor.red49,
                                ),
                              ),
                          ],
                        ),
                      )),
                  SizedBox(height: 4.h),
                  Obx(() => customButton(
                        width: double.infinity,
                        onPressed: _handleContinue,
                        textWidget: semiBoldDynamic(
                          Strings.continue1,
                          textSize: 17.sp,
                          textColor: MyColor.white,
                          ),
                        bgColor: MyColor.green3E,
                        height: 6.h,
                        borderRadius: 14,
                        isEnabled: !controller.isLoading.value,
                      )),
                  SizedBox(height: 2.h),
                  regularDynamic(
                    Strings.mobilePrivacyNote,
                    textSize: 12.sp,
                    textColor: MyColor.grey75,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 6.h),
                ],
              ),
            ),
          ),
        ),
      ),
    ));
  }

  void _handleContinue() async {
    // Close the keyboard
    FocusScope.of(Get.context!).unfocus();
    
    final phoneNumber = controller.mobileTextController.text;
    if (phoneNumber.isEmpty) {
      controller.mobileError.value = Strings.pleaseEnterMobileNumber;
      return;
    }
    if (RegExp(r'\D').hasMatch(phoneNumber)) {
      controller.mobileError.value = Strings.mobileNumberFormatError;
      return;
    }
    if (phoneNumber.length != 10) {
      if (phoneNumber.length < 10) {
        controller.mobileError.value = Strings.mobileNumberTooShort;
      } else {
        controller.mobileError.value = Strings.mobileNumberTooLong;
      }
      return;
    }
    controller.mobileError.value = "";
    controller.isLoading.value = true;
    try {
      final email = Get.arguments['email'] as String;
      // Call the update number API
      final result = await controller.updateMobileForGoogle(email, phoneNumber);

      if (!result['success']) {
        // Display the error message on screen instead of as a snackbar
        controller.mobileError.value = result['message'];
      } else {
        // If successful, navigate to dashboard (this is handled in the controller)
        Get.offAllNamed(Routes.dashboard);
      }
    } catch (e) {
      controller.mobileError.value = Strings.mobileUpdateFailed;
    } finally {
      controller.isLoading.value = false;
    }
  }
  
  Future<bool> _showExitConfirmationDialog() async {
    return await Get.dialog<bool>(
      AlertDialog(
        title: boldDynamic(
          Strings.cancelRegistration,
          textSize: 18.sp,
          textColor: MyColor.black,
        ),
        content: regularDynamic(
          Strings.cancelRegistrationMessage,
          textSize: 16.sp,
          textColor: MyColor.grey75,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: regularDynamic(
              Strings.cancel,
              textSize: 16.sp,
              textColor: MyColor.green3E,
            ),
          ),
          TextButton(
            onPressed: () {
              logout();
              // Clear the text field before navigating away
              try {
                controller.mobileTextController.clear();
              } catch (e) {
                // Ignore if controller is already disposed
              }
            },
            child: boldDynamic(
              Strings.yesCancelRegistration,
              textSize: 16.sp,
              textColor: MyColor.red49,
            ),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    ) ?? false;
  }
}
