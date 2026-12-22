import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/model/dashboard.dart';
import 'package:vendor/services/api_service.dart';

class DashboardService {
 static Future<Dashboard> getDashboard({bool forceRefresh = false}) async {
    try {
      var res =
          await ApiService.instance.getRequest(endpoint: 'vendor/dashboard',forceRefresh: forceRefresh);
      return Dashboard.fromJson(res['data']);
    } catch (e) {
      showSnackBar(e);
      return Dashboard();
    }
  }
}
