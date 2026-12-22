import 'package:get/get.dart';
import 'package:vendor/model/dashboard.dart';
import 'package:vendor/services/dashboard.dart';
import 'package:vendor/utils/controller.dart';

class HomeController extends GetxController {
  RxBool isLoading = false.obs;
  Dashboard dashboard = Dashboard();

  @override
  Future<void> onInit() async {
    super.onInit();
    await loadDashboard();
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    dashboard = await DashboardService.getDashboard(forceRefresh: true);
    isLoading.value = false;
  }
  toNewOrders() {
    var dashboardController = getDashboardController();
    dashboardController.currentIndex = 2;
    dashboardController.update();
  }

  toOnGoingOrders() {
    var dashboardController = getDashboardController();
    dashboardController.currentIndex = 2;


    var orderController = getOrderController();
    orderController.tabController.index = 2;
    orderController.isLoading.value = false;
    orderController.update();
    dashboardController.update();
  }
}
