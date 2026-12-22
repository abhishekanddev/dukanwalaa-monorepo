import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/services/api_service.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';

class VendorService {
  Future<List<Vendor>> loadNearbyVendors(double lat, double long) async {
    List<Vendor> vendors = [];
    try {
      var res = await ApiService.instance.postRequest(
          endpoint: 'vendor/nearbyVendors',
          data: {"latitude": lat, "longitude": long});
      if (res == null) {
        return [];
      }
      List<dynamic> data = res['data'];
      vendors = data.map((e) => Vendor.fromJson(e)).toList();
    } catch (e) {
      showSnackBar(e);
    }
    return vendors;
  }

  //Get Vendor Details
  static Future<void> checkVendorDetails() async {
    try {
      var selectedVendorId = UserConstant.currentVendor.id;
      var res = await ApiService.instance
          .getRequest(endpoint: 'vendor/$selectedVendorId');

      if (res == null) {
        return;
      }
      var vendor = Vendor.fromJson(res['data']);
      //Check if vendor is blocked
      if (vendor.status == 'ACTIVE') {
        //update vendor in cache
        await CacheManager().writeVendor(vendor);
      } else {
        // await CacheManager().removeData(CacheManager.selectedVendorId);
      }
    } catch (e) {
      showSnackBar(e);
    }
  }
}
