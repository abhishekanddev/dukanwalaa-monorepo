import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/env/env.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/model/order.dart';
import 'package:dukannwalaa/services/api_service.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentService {
  static initiatePayment({required Order order, onSuccess, onFailure}) async {
    kPrint('initiatePayment');
    String? orderId = await createOrder(order);
    if (orderId == null) {
      onFailure(PaymentFailureResponse(404, 'Something went wrong', null));
      return;
    }
    Customer? customer = CacheManager().readUser();
    Razorpay razorpay = Razorpay();
    var options = {
      //release mode
      'key': kReleaseMode ? Env.rPayKeyProd : Env.rPayKey,
      'amount': order.totalAmount! * 100, // Amount in paise
      'order_id': orderId,
      'name': order.name,
      'description': 'Order Payment',
      'prefill': {
        'contact': order.mobile,
        'email': customer?.email ?? '',
        'customerId': UserConstant.customer.id
      },
      "notes": [
        UserConstant.currentVendor.id,
        UserConstant.currentVendor.name,
        UserConstant.customer.id,
        UserConstant.customer.displayName
      ]
    };
    try {
      razorpay.open(options);
    } catch (e) {
      kPrint(e.toString());
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS,
        (response) => _handlePaymentSuccess(response, onSuccess));
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR,
        (response) => _handlePaymentError(response, onFailure));
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET,
        (response) => _handleExternalWallet(response, onFailure));
  }

  static void _handlePaymentSuccess(
      PaymentSuccessResponse response, onSuccess) {
    // Handle successful payment
    kPrint("Payment Success: ${response.paymentId}");
    onSuccess(response);
  }

  static void _handlePaymentError(PaymentFailureResponse response, onFailure) {
    // Handle payment failure
    kPrint("Payment Failed: ${response.message}");
    onFailure(response);
  }

  static void _handleExternalWallet(
      ExternalWalletResponse response, onFailure) {
    kPrint("External Wallet: ${response.walletName}");
    onFailure(response);
  }

  static Future<String?> createOrder(Order order) async {
    try {
      String endPoint =
          kDebugMode ? 'payment/test/create-order' : 'payment/create-order';
      var res =
          await ApiService.instance.postRequest(endpoint: endPoint, data: {
        "amount": order.totalAmount?.toInt(),
        "currency": "INR",
        "receipt": order.id,
        "customerId": order.customerId,
        "vendorId": order.vendorId,
        "paymentMode": order.paymentMode,
      });

      if (res['data'] != null) {
        return res['data']['id'];
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<bool> verifyPayment(PaymentSuccessResponse response) async {
    try {
      String endPoint =
          kDebugMode ? 'payment/test/verify-payment' : 'payment/verify-payment';
      var res =
          await ApiService.instance.postRequest(endpoint: endPoint, data: {
        "payment_id": response.paymentId,
        "order_id": response.orderId,
        "signature": response.signature,
      });

      return res['status'] as bool;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> checkWebhookStatus(String orderId) async {
    try {
      String endPoint = kDebugMode
          ? 'payment/test/webhookStatus/$orderId'
          : 'payment/webhookStatus/$orderId';
      final res = await ApiService.instance.getRequest(endpoint: endPoint);
      return res['status'] as bool;
    } catch (e) {
      debugPrint("Error checking webhook status: $e");
      return false;
    }
  }
}
