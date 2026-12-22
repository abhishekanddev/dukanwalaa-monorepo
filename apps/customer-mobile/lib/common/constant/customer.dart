import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:get/get.dart';

class UserConstant {
  //Vendor
  static Vendor  currentVendor = Vendor();
  static RxList<Vendor> localVendors = <Vendor>[].obs;

  //Customer
  static Customer customer = Customer();
}
