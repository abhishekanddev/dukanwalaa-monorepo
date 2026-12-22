import 'package:dukannwalaa/utility/alert_box.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentUtils {
  static handleRazorPayFailure(PaymentFailureResponse response) {
    kPrint(
        'Payment Failed - Code: ${response.code}, Message: ${response
            .message}');
    if (response.error != null) {
      kPrint('Error details: ${response.error}');
    }

    // Handle different error scenarios based on response data
    if (response.message == null || response.message == 'undefined') {
      alertBox(
          title: 'Payment Cancelled',
          middleText: 'Your payment process was cancelled.');
    } else {
      // Check error codes
      switch (response.code) {
        case 2: // BAD_REQUEST_ERROR in Razorpay
          alertBox(
              title: 'Invalid Request',
              middleText:
              'There was an issue with the payment request. Please try again.');
          break;

        case 0: // NETWORK_ERROR in Razorpay
          alertBox(
              title: 'Network Error',
              middleText: 'Please check your internet connection and try again.');
          break;

        case 1: // INVALID_OPTIONS in Razorpay
          alertBox(
              title: 'Configuration Error',
              middleText:
              'There was an issue with the payment configuration. Please contact support.');
          break;

        case 3: // PAYMENT_CANCELLED in Razorpay
          alertBox(
              title: 'Payment Cancelled',
              middleText: 'You cancelled the payment process.');
          break;

        default:
        // Check for common error patterns in the message or error details
          String errorMessage = response.message?.toLowerCase() ?? '';
          Map<dynamic, dynamic>? errorDetails = response.error;

          if (errorMessage.contains('timeout') ||
              errorDetails?['reason'] == 'timeout') {
            alertBox(
                title: 'Payment Timeout',
                middleText: 'The payment process timed out. Please try again.');
          } else if (errorMessage.contains('authentication') ||
              errorMessage.contains('auth')) {
            alertBox(
                title: 'Authentication Failed',
                middleText:
                'Payment authentication failed. Please try again with valid credentials.');
          } else if (errorMessage.contains('insufficient') ||
              errorMessage.contains('balance')) {
            alertBox(
                title: 'Insufficient Funds',
                middleText:
                'There are insufficient funds in your account. Please try another payment method.');
          } else if (errorMessage.contains('invalid') &&
              errorMessage.contains('card')) {
            alertBox(
                title: 'Invalid Card',
                middleText:
                'The card information provided is invalid. Please check and try again.');
          } else if (errorMessage.contains('expired')) {
            alertBox(
                title: 'Expired Card',
                middleText:
                'Your card has expired. Please use a different card.');
          } else {
            // Generic error message for unhandled cases
            alertBox(
                title: 'Payment Error',
                middleText:
                'An error occurred during payment (Code: ${response
                    .code}). Please try again later or contact support.');
          }
      }
    }
  }
}