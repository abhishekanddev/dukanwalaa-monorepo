import 'package:dukannwalaa/model/order.dart';
import 'package:dukannwalaa/model/order_paging_response.dart';
import 'package:dukannwalaa/services/order.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class OrderController extends GetxController {
  RxList<Order> orders = <Order>[].obs;

  var isLoading = false.obs;
  RxString orderStatus = ''.obs;


  final PagingController<int, Order> _pagingOrderController =
      PagingController(firstPageKey: 1);

  PagingController<int, Order> get pagingOrderController =>
      _pagingOrderController;

  @override
  void onInit() async {
    super.onInit();
    _pagingOrderController.addPageRequestListener((pageKey) {
      fetchOrder(pageKey);
    });
  }

  fetchOrder(int pageKey) async {
    try {
      final PagingOrderData response =
          await OrderService.fetchOrders(page: pageKey, pageSize: 10,orderStatus: orderStatus.value);

      final hasNextPage =
          response.metadata.hasNextPage; // Check if there are more items
      if (hasNextPage) {
        final nextPageKey = pageKey + 1;
        _pagingOrderController.appendPage(response.data, nextPageKey);
      } else {
        _pagingOrderController.appendLastPage(response.data);
      }
    } catch (error) {
      _pagingOrderController.error = error;
    }
  }

  void toggleSelection(int index) {
    statusData[index]['isSelected'] = !statusData[index]['isSelected'];
    orderStatus.value = statusData
        .where((element) => (element['isSelected'] == true))
        .map((e) => e['status'])
        .toString()
        .replaceAll('(', '')
        .replaceAll(')', '');
    statusData.refresh();
    pagingOrderController.refresh();
  }

  RxList<Map<String, dynamic>> statusData = [
    {
      'name': 'New',
      'status': 'AWAITING_CONFIRMATION',
      'count': 0,
      'isSelected': false
    },
    {
      'name': 'In Progress',
      'status': 'IN_PROGRESS',
      'count': 0,
      'isSelected': false
    },
    {
      'name': 'Delivery',
      'status': 'OUT_FOR_DELIVERY',
      'count': 0,
      'isSelected': false
    },
    {
      'name': 'Complete',
      'status': 'COMPLETED',
      'count': 0,
      'isSelected': false
    },
    {'name': 'Reject', 'status': 'REJECTED', 'count': 0, 'isSelected': false},
    {'name': 'Cancel', 'status': 'CANCELLED', 'count': 0, 'isSelected': false},
  ].obs;
}
