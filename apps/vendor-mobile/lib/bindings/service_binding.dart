import 'package:get/get.dart';
import 'package:vendor/utils/lifecycle_event_handler.dart';
import '../services/app_links_service.dart';

class ServiceBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AppLinksService()).init();
    Get.put(LifecycleEventHandler());
  }
}
