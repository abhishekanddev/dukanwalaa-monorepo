import 'package:dukannwalaa/common/widgets/text_fields.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/api_service.dart';
import 'package:dukannwalaa/services/auth_service.dart';
import 'package:dukannwalaa/services/unified_session_service.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/conection_listener.dart';
import 'package:dukannwalaa/utility/fcm_token_util.dart';
import 'package:dukannwalaa/utility/google_sign_in_util.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sms_autofill/sms_autofill.dart';

class LoginController extends GetxController {
  TextEditingController mobileTextController = TextEditingController();
  RxBool isOtpSent = false.obs;
  RxBool isLoading = false.obs;
  RxString mobileError = ''.obs;
  String orderId = "";

  RxBool isGoogleLoading = false.obs;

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
    // mobileTextController.addListener(_textChangeListener);
    // _getHintPhoneNumber();
  }

  // Create a new TextEditingController
  void resetMobileController() {
    try {
      // Dispose the old controller if it exists
      if (mobileTextController.hasListeners) {
        mobileTextController.removeListener(_textChangeListener);
      }
      mobileTextController.dispose();
    } catch (e) {
      // Ignore if already disposed
    }
    
    // Create a new controller
    final newController = TextEditingController();
    mobileTextController = newController;
    mobileError.value = '';
  }

  @override
  void onClose() {
    // Remove listener when controller is closed
    try {
      if (mobileTextController.hasListeners) {
        mobileTextController.removeListener(_textChangeListener);
      }
      mobileTextController.dispose();
    } catch (e) {
      // Controller might already be disposed
      kPrint("Error disposing mobileTextController: $e");
    }
    super.onClose();
  }

  // Request the phone hint from sms_autofill
  Future<void> _getHintPhoneNumber() async {
    try {
      final phoneNumber = await SmsAutoFill().hint;
      if (phoneNumber != null) {
        // Format the phone number before setting it to the controller
        final formattedNumber =
            PhoneNumberFormatter.formatPhoneNumber(phoneNumber);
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

      final data = await ApiService.instance.postRequest(
          data: {'mobile': mobileTextController.text.toString()},
          endpoint: "auth/sendotp",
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

// Google Sign-In login flow
  RxString googleSignInError = ''.obs;

  Future<void> signInWithGoogle() async {
    isGoogleLoading.value = true;
    googleSignInError.value = ''; // Clear any previous errors
    
    try {
      final googleUser = await GoogleSignInUtil.signIn();
      if (googleUser == null) {
        // User cancelled the sign-in
        isGoogleLoading.value = false;
        return;
      }

      // Get authentication details
      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        googleSignInError.value = 'Failed to get Google ID token.';
        isGoogleLoading.value = false;
        return;
      }

      // Get FCM token for push notifications
      final fcmToken = await FCMTokenUtil.getToken();
      
      // Call backend API to login with Google ID token
      final response = await ApiService.instance.postRequest(
          endpoint: 'auth/google/login',
          data: {
            'idToken': idToken,
            'fcmToken': fcmToken,
          },
          isMessageVisible: false);

      if (response == null) {
        googleSignInError.value = 'Failed to login with Google. Please try again.';
        isGoogleLoading.value = false;
        return;
      }

      // Check if the response indicates an error
      if (response['success'] == false) {
        googleSignInError.value = response['message'] ?? 'Authentication failed';
        isGoogleLoading.value = false;
        return;
      }

      // Check if mobile number is not found
      if (response['message'] == "MOBILE_NOT_FOUND") {
        // Navigate to mobile number input screen
        Get.toNamed(Routes.loginMobileInputForGoogle, arguments: {
          'email': response['data']['email'],
          'name': response['data']['name']
        });
        isGoogleLoading.value = false;
        return;
      }

      // If we get here, login was successful
      final customer = response['data']['customer'];
      final token = response['data']['token'];

      if (customer == null || token == null) {
        googleSignInError.value = 'Invalid response from server.';
        isGoogleLoading.value = false;
        return;
      }

      // Save token and user info
      await AuthService.saveToken(token);
      await CacheManager().writeUser(Customer.fromJson(customer));
      await UnifiedSessionService.to.syncUnifiedAccount();

      // Navigate to dashboard
      Get.offAllNamed(Routes.dashboard);
    } catch (e) {
      kPrint('Google sign-in error: $e'); // Add this for debugging
      googleSignInError.value = 'Google login failed: ${e.toString()}';
    } finally {
      isGoogleLoading.value = false;
    }
  }

  // Update mobile number for Google-authenticated user
  Future<Map<String, dynamic>> updateMobileForGoogle(String email, String mobile) async {
    isLoading.value = true;
    try {
      final response = await ApiService.instance.postRequest(
          endpoint: 'auth/google/update-mobile',
          data: {'email': email, 'mobile': mobile},
          isMessageVisible: false);

      if (response == null) {
        return {
          'success': false,
          'message': 'Failed to update mobile number. Please try again.'
        };
      }

      // Check if the response indicates an error (like mobile already attached to another email)
      if (response['success'] == false) {
        // Handle specific error cases
        if (response['message'] == "MOBILE_ALREADY_EXISTS") {
          return {
            'success': false,
            'message': 'This mobile number is already attached to another account. Please use a different number.'
          };
        } else {
          return {
            'success': false,
            'message': response['message'] ?? 'Failed to update mobile number.'
          };
        }
      }

      final customer = response['data']['customer'];
      final token = response['data']['token'];

      if (customer == null || token == null) {
        return {
          'success': false,
          'message': 'Invalid response from server.'
        };
      }

      // Save token and user info
      await AuthService.saveToken(token);
      await CacheManager().writeUser(Customer.fromJson(customer));
      await UnifiedSessionService.to.syncUnifiedAccount();

      // Return success
      return {
        'success': true,
        'message': 'Login successful!'
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update mobile number: ${e.toString()}'
      };
    } finally {
      isLoading.value = false;
    }
  }
}
