import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/model/vendor.dart';
import 'package:vendor/services/api_service.dart';
import 'package:vendor/utils/cache_manager.dart';

class UserService {
  static Future<Vendor> getVendor({forceRefresh=false}) async {
    Vendor? vendor = CacheManager().readVendor();
    try {
      var res =
          await ApiService.instance.getRequest(endpoint: 'vendor/account',forceRefresh: forceRefresh);
      vendor = Vendor.fromJson(res['data']);
      CacheManager().writeVendor(vendor);
      return vendor;
    } catch (e) {
      showSnackBar(e);
      return Vendor();
    }
  }
}
