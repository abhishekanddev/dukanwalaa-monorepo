import 'package:flutter/material.dart';
import 'package:vendor/common/widgets/text_fields.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/routes/routes.dart';
import 'package:vendor/services/api_service.dart';
import 'package:vendor/services/google_auth_service.dart';
import 'package:vendor/utils/conection_listener.dart';
import 'package:vendor/utils/utility.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:sms_autofill/sms_autofill.dart';

class LoginController extends GetxController {
  final TextEditingController mobileTextController = TextEditingController();
  RxBool isOtpSent = false.obs;
  RxBool isLoading = false.obs;
  RxBool isGoogleLoading = false.obs;
  RxString mobileError = ''.obs;
  String orderId = "";

  // Function to handle text changes
  void _textChangeListener() {
    // Validate the mobile number
    // The formatting is now handled by the PhoneNumberFormatter in the TextField
    validateMobile(mobileTextController.text);
  }

  @override
  void onInit() {
    super.onInit();
    ConnectionStatusChange().initConnectivity();
    // Add listener to catch all text changes including paste operations
    mobileTextController.addListener(_textChangeListener);
    // _getHintPhoneNumber();
  }

  @override
  void onClose() {
    // Remove listener when controller is closed
    mobileTextController.removeListener(_textChangeListener);
    mobileTextController.dispose();
    super.onClose();
  }

  // Request the phone hint from sms_autofill
  Future<void> _getHintPhoneNumber() async {
    try {
      final phoneNumber = await SmsAutoFill().hint;
      if (phoneNumber != null) {
        // Format the phone number before setting it to the controller
        final formattedNumber = PhoneNumberFormatter.formatPhoneNumber(phoneNumber);
        mobileTextController.text = formattedNumber;

        // If we have a valid phone number, send OTP
        if (mobileTextController.text.isNotEmpty) {
          sendOtp();
        }
      }
    } catch (e) {
      kPrint("Failed to retrieve phone number hint: $e");
    }
  }

  // Validate mobile number input
  void validateMobile(String value) {
    // Clear error if empty (to avoid showing error while user is still typing)
    if (value.isEmpty) {
      mobileError.value = "";
      return;
    }

    // Check if contains non-digit characters
    if (RegExp(r'\D').hasMatch(value)) {
      mobileError.value =
      "Please enter numbers only, without spaces or special characters";
      return;
    }

    // Check length - show different messages based on current length
    if (value.length < 10) {
      // Only show error if user has typed at least 3 digits
      if (value.length >= 3) {
        int remaining = 10 - value.length;
        mobileError.value =
        "Please enter $remaining more digit${remaining > 1 ? 's' : ''}";
      } else {
        mobileError.value = "";
      }
    } else if (value.length > 10) {
      mobileError.value = "Mobile number should be exactly 10 digits";
    } else {
      // Valid 10-digit number
      mobileError.value = "";
    }
  }

  // Send OTP to the mobile number
  sendOtp() async {
    // Validate mobile number before sending OTP
    validateMobile(mobileTextController.text);
    if (mobileError.value.isNotEmpty) {
      // Show error in a more user-friendly way
      showSnackBar(mobileError.value,
          backgroundColor: Colors.red.shade700, duration: 3);
      return;
    }

    try {
      isOtpSent.value = true;
      isLoading.value = true;

      final data = await ApiService.instance.getRequest(
          forceRefresh: true,
          endpoint: "vendor/sendotp/${mobileTextController.text.toString()}",
          isMessageVisible: false); // We'll handle messages ourselves

      orderId = data['data']["order_id"];

      // Navigate to OTP screen
      Get.toNamed(Routes.otp, arguments: {
        'mobileNumber': mobileTextController.text,
        'orderId': orderId
      });
    } catch (e) {
      // Handle error with a more user-friendly message
      String errorMessage = e.toString();

      // Categorize errors for better user feedback
      if (errorMessage.contains('connection') ||
          errorMessage.contains('network')) {
        errorMessage =
        'Network error: Please check your internet connection and try again.';
        mobileError.value = "Network error. Please check your connection.";
      } else if (errorMessage.contains('timeout')) {
        errorMessage =
        'Server is taking too long to respond. Please try again later.';
        mobileError.value = "Server timeout. Please try again later.";
      } else if (errorMessage.contains('not found') ||
          errorMessage.contains('404')) {
        errorMessage = 'Service unavailable. Please try again later.';
        mobileError.value = "Service unavailable. Please try again later.";
      } else if (errorMessage.contains('invalid') ||
          errorMessage.contains('incorrect')) {
        errorMessage =
        'Invalid phone number format. Please check and try again.';
        mobileError.value =
        "Invalid phone number format. Please check and try again.";
      } else {
        // Generic error message
        errorMessage = 'Failed to send OTP. Please try again.';
        mobileError.value = "Failed to send OTP. Please try again.";
      }

      // Show error message in snackbar
      showSnackBar(errorMessage,
          backgroundColor: Colors.red.shade700, duration: 3);
    } finally {
      isLoading.value = false;
    }
  }

  // Google Sign-In method
  Future<void> signInWithGoogle() async {
    try {
      isGoogleLoading.value = true;
      
      final success = await GoogleAuthService.signInWithGoogle();
      
      if (!success) {
        // Error handling is done in GoogleAuthService
        kPrint('Google Sign-In failed');
      }
    } catch (e) {
      kPrint('Google Sign-In error in controller: $e');
      showSnackBar('Failed to sign in with Google. Please try again.',
          backgroundColor: Colors.red.shade700, duration: 3);
    } finally {
      isGoogleLoading.value = false;
    }
  }
}
