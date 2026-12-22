import 'package:get/get.dart';
import '../controller/login.dart';
import '../services/app_links_service.dart';
import '../services/unified_session_service.dart';
import '../utility/lifecycle_event_handler.dart';

class ServiceBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(UnifiedSessionService(), permanent: true);
    Get.put(AppLinksService()).init();
    Get.put(LifecycleEventHandler());
    
    // Initialize LoginController as a permanent instance
    Get.put(LoginController(), permanent: true);
  }
}
