import 'dart:async';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/model/customer.dart';
import 'package:vendor/services/api_service.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/utility.dart';

class AuthService {
  static String? _token;

  static Future<void> refreshToken() async {
    // Simulate API token refresh
    await Future.delayed(const Duration(seconds: 2));
    _token = "newToken"; // Update token
    kPrint("Token refreshed.");
  }

  static String? get token => _token;

  static Future<void> saveToken(String token) async {
    await CacheManager().writeString(key: CacheManager.authToken, value: token);
  }

  static Future<Customer> getUser() async {
    Customer customer = Customer();
    try {
      var res = await ApiService.instance.getRequest(endpoint: 'auth/account');
      customer = Customer.fromJson(res['data']);
    } catch (e) {
      showSnackBar(e);
    }
    return customer;
  }

  static Future<bool> updateAccount(Customer customer) async {
    try {
      await ApiService.instance.putRequest(
          endpoint: 'auth/account',
          data: customer.toJson(),
          isMessageVisible: true);
      return true;
    } catch (e) {
      showSnackBar(e);
    }
    return false;
  }
}
