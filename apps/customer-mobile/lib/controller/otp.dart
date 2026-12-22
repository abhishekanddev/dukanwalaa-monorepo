import 'dart:async';

import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/api_service.dart';
import 'package:dukannwalaa/services/auth_service.dart';
import 'package:dukannwalaa/services/unified_session_service.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/fcm_token_util.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sms_autofill/sms_autofill.dart';

class OtpController extends GetxController {
  var cacheManager = CacheManager();
  var mobileNumber = '';
  String orderId = "";
  var otpCode = ''.obs;
  var isLoading = false.obs;
  late TextEditingController otpController;

  RxBool isResendOtpButtonVisible = false.obs;

  var resendCount = 0.obs; // Observable counter
  var timerSeconds = 60.obs; // Countdown time in seconds
  Timer? _otpTimer;

  Timer? _otpVerifyApiDebounceTimer;

  RxString errorMsg = ''.obs;

  @override
  void onInit() {
    super.onInit();
    otpController = TextEditingController();
    mobileNumber = Get.arguments['mobileNumber'];
    orderId = Get.arguments['orderId'];
    startOtpTimer(); // Start timer when screen loads
    listenOtp();
  }

  void startOtpTimer() {
    isResendOtpButtonVisible.value = false;
    timerSeconds.value = 60; // Reset timer to 60 seconds

    _otpTimer?.cancel(); // Cancel previous timer if running
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timerSeconds.value > 0) {
        timerSeconds.value--;
      } else {
        timer.cancel();
        isResendOtpButtonVisible.value = true;
      }
    });
  }

  listenOtp() async {
    await SmsAutoFill().listenForCode();
  }

  verifyOTP(String otp) async {
    if (_otpVerifyApiDebounceTimer?.isActive ?? false) {
      _otpVerifyApiDebounceTimer?.cancel();
    }

    _otpVerifyApiDebounceTimer =
        Timer(const Duration(milliseconds: 500), () async {
      // Validate OTP
      if (otp.length != 6) {
        errorMsg.value = 'Please enter a valid 6-digit OTP';
        showSnackBar(errorMsg.value, backgroundColor: Colors.red.shade700);
        return;
      }

      try {
        isLoading.value = true;
        hideKeyboard();
        errorMsg.value = ''; // Clear any previous errors

        // Show verification in progress message
        showSnackBar('Verifying your OTP...', 
          backgroundColor: Colors.green.shade700,
          duration: 1
        );

        // Get FCM token for push notifications
        final fcmToken = await FCMTokenUtil.getToken();
        
        final data = await ApiService.instance
            .postRequest(endpoint: "auth/verifyotp", data: {
          "mobile": mobileNumber,
          "orderId": orderId,
          "otp": otp,
          "fcmToken": fcmToken,
        });

        // Save authentication data
        await AuthService.saveToken(data['data']['token']);
        Customer customer = Customer.fromJson(data['data']['customer']);
        await cacheManager.writeUser(customer);
        await UnifiedSessionService.to.syncUnifiedAccount();

        // Handle different user statuses
        if (customer.status == StringConstant.userBlock) {
          errorMsg.value = 'Your account has been blocked. Please contact customer support for assistance.';
          showSnackBar(errorMsg.value, 
            backgroundColor: Colors.red.shade700,
            duration: 4
          );
        } else if (customer.status == StringConstant.userDeactivate) {
          // Show success message before navigation
          showSnackBar('Account verified successfully!', 
            backgroundColor: Colors.green.shade700,
            duration: 2
          );

          Get.offAllNamed(Routes.deleteUserData,
              arguments: {'isAccountDeleted': true});
        } else {
          // Show success message before navigation
          showSnackBar('Login successful! Redirecting to dashboard...', 
            backgroundColor: Colors.green.shade700,
            duration: 2
          );

          // Add a small delay for the user to see the success message
          await Future.delayed(const Duration(milliseconds: 1500));
          Get.offAllNamed(Routes.dashboard);
        }
      } catch (e) {
        // Handle error with a more user-friendly message
        String errorMessage = e.toString();

        if (errorMessage.contains('Invalid OTP') || 
            errorMessage.contains('incorrect') || 
            errorMessage.contains('wrong')) {
          errorMsg.value = 'The OTP you entered is incorrect. Please try again.';
        } else if (errorMessage.contains('expired')) {
          errorMsg.value = 'The OTP has expired. Please request a new one.';
        } else if (errorMessage.contains('connection')) {
          errorMsg.value = 'Network error. Please check your internet connection and try again.';
        } else if (errorMessage.contains('timeout')) {
          errorMsg.value = 'Server is taking too long to respond. Please try again.';
        } else {
          errorMsg.value = 'Verification failed. Please try again.';
        }

        showSnackBar(errorMsg.value, 
          backgroundColor: Colors.red.shade700,
          duration: 3
        );
      } finally {
        isLoading.value = false;
        hideKeyboard();
      }
    });
  }

  reSendOtp() async {
    // Check if maximum resend attempts reached
    if (resendCount.value >= 2) {
      hideKeyboard();
      errorMsg.value = "Maximum OTP resend attempts reached. Please try again later.";

      showSnackBar(
        "Maximum OTP attempts reached. Redirecting to login...",
        backgroundColor: Colors.orange.shade700,
        duration: 3
      );

      // Add a small delay before navigating back
      await Future.delayed(const Duration(milliseconds: 1500));
      Get.back();
      return;
    }

    try {
      // Increase the counter
      resendCount.value++;

      // Show loading state
      isLoading.value = true;
      errorMsg.value = ''; // Clear any previous errors

      // Show resending message
      showSnackBar(
        "Resending OTP to +91 $mobileNumber...",
        backgroundColor: Colors.blue.shade700,
        duration: 2
      );

      // Make API request
      await ApiService.instance.getRequest(
        endpoint: "auth/resendotp/$orderId",
        isMessageVisible: false, // We'll handle messages ourselves
        forceRefresh: true
      );

      // Clear OTP field
      otpController.clear();
      otpCode.value = '';

      // Show success message
      showSnackBar(
        "New OTP sent successfully! Please check your messages.",
        backgroundColor: Colors.green.shade700,
        duration: 3
      );

      // Reset resend button visibility
      isResendOtpButtonVisible.value = false;

      // Restart timer after a short delay
      Future.delayed(const Duration(seconds: 1), () {
        startOtpTimer();
      });

    } catch (e) {
      // Handle error with a more user-friendly message
      String errorMessage = e.toString();

      if (errorMessage.contains('connection')) {
        errorMsg.value = 'Network error. Please check your internet connection and try again.';
      } else if (errorMessage.contains('timeout')) {
        errorMsg.value = 'Server is taking too long to respond. Please try again.';
      } else if (errorMessage.contains('limit')) {
        errorMsg.value = 'OTP resend limit reached. Please try again later.';
      } else {
        errorMsg.value = 'Failed to resend OTP. Please try again.';
      }

      showSnackBar(
        errorMsg.value,
        backgroundColor: Colors.red.shade700,
        duration: 3
      );

    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    otpController.dispose();
    super.onClose();
  }

  @override
  void dispose() {
    SmsAutoFill().unregisterListener();
    super.dispose();
  }
}
