import 'package:dukannwalaa/common/constant/cart.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/api_service.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:get/get.dart';

import '../common/constant/customer.dart';

class CustomerService {
  static Future<Customer?> getCustomer() async {
    try {
      var res = await ApiService.instance.getRequest(endpoint: 'auth/account');
      Customer customer = Customer.fromJson(res['data']);
      if (customer.status == StringConstant.userActive) {
        CacheManager cacheManager = CacheManager();
        await cacheManager.writeUser(customer);
        return customer;
      } else {
        showSnackBar('Please login');
        Get.toNamed(Routes.login);
        return null;
      }
    } catch (e) {
      showSnackBar('Please login');
      Get.toNamed(Routes.login);
      return null;
    }
  }
}

loadCustomerData() async {
  //Load Customer and Vendor
  Vendor currentVendor = CacheManager().readVendor() ?? Vendor();
  // UserConstant.localVendors.value = CacheManager().readAllVendor();
  // UserConstant.currentVendor.value = currentVendor;
  UserConstant.customer = CacheManager().readUser() ?? Customer();

  //Load Cart Values
  CartConstant.freeDeliveryOrderAmount =
      currentVendor.freeDeliveryOrderAmount ?? 0;
  CartConstant.deliveryAmount = currentVendor.deliveryCharge ?? 0;
  CartConstant.minimumOrderAmount = currentVendor.minOrderSizeAmount ?? 0;
  CartConstant.platformFee = currentVendor.platformFee ?? 0;
}
