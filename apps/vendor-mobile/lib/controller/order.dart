import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:vendor/model/order.dart';
import 'package:vendor/model/paging_response.dart';
import 'package:vendor/services/order.dart';
import 'package:vendor/utils/string_constant.dart';

class OrderController extends GetxController
    with GetSingleTickerProviderStateMixin {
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

  late TabController tabController;
  var isLoading = false.obs;

  RxString orderStatus = ''.obs;
  final PagingController<int, Order> _pagingNewOrderController =
      PagingController(firstPageKey: 1);
  final PagingController<int, Order> _pagingOnGoingOrderController =
      PagingController(firstPageKey: 1);
  final PagingController<int, Order> _pagingAllOrderController =
      PagingController(firstPageKey: 1);

  PagingController<int, Order> get pagingPendingOrderController =>
      _pagingOnGoingOrderController;

  PagingController<int, Order> get pagingNewOrderController =>
      _pagingNewOrderController;

  PagingController<int, Order> get pagingAllOrderController =>
      _pagingAllOrderController;

  @override
  void onInit() async {
    super.onInit();

    tabController =
        TabController(length: 3, vsync: this); // Adjust length as needed
    tabController.addListener(() {});

    _pagingNewOrderController.addPageRequestListener((pageKey) {
      fetchNewOrderPage(pageKey);
    });

    fetchGoingOnOrderPage(1);
    _pagingOnGoingOrderController.addPageRequestListener((pageKey) {
      fetchGoingOnOrderPage(pageKey);
    });

    fetchAllOrderPage(1);
    _pagingAllOrderController.addPageRequestListener((pageKey) {
      fetchAllOrderPage(pageKey);
    });
  }

  Future<void> fetchNewOrderPage(int pageKey) async {
    try {
      final PagingOrderData response = await OrderService.fetchOrders(
          page: pageKey, pageSize: 10, orderStatus: 'AWAITING_CONFIRMATION');

      final hasNextPage =
          response.metadata.hasNextPage; // Check if there are more items
      if (hasNextPage) {
        final nextPageKey = pageKey + 1;
        _pagingNewOrderController.appendPage(response.data, nextPageKey);
      } else {
        _pagingNewOrderController.appendLastPage(response.data);
      }
    } catch (error) {
      _pagingNewOrderController.error = error;
    }
  }

  Future<void> fetchGoingOnOrderPage(int pageKey) async {
    try {
      final PagingOrderData response = await OrderService.fetchOrders(
          page: pageKey,
          pageSize: 10,
          orderStatus: 'IN_PROGRESS,OUT_FOR_DELIVERY');

      final hasNextPage =
          response.metadata.hasNextPage; // Check if there are more items
      if (hasNextPage) {
        final nextPageKey = pageKey + 1;
        _pagingOnGoingOrderController.appendPage(response.data, nextPageKey);
      } else {
        _pagingOnGoingOrderController.appendLastPage(response.data);
      }
    } catch (error) {
      _pagingOnGoingOrderController.error = error;
    }
  }

  Future<void> fetchAllOrderPage(int pageKey) async {
    try {
      final PagingOrderData response = await OrderService.fetchOrders(
          page: pageKey, pageSize: 10, orderStatus: orderStatus.value);

      final hasNextPage =
          response.metadata.hasNextPage; // Check if there are more items
      if (hasNextPage) {
        final nextPageKey = pageKey + 1;
        _pagingAllOrderController.appendPage(response.data, nextPageKey);
      } else {
        _pagingAllOrderController.appendLastPage(response.data);
      }
    } catch (error) {
      _pagingAllOrderController.error = error;
    }
  }

  void toggleSelection(int index) {
    // setState(() {
    statusData[index]['isSelected'] = !statusData[index]['isSelected'];
    orderStatus.value = statusData
        .where((element) => (element['isSelected'] == true))
        .map((e) => e['status'])
        .toString()
        .replaceAll('(', '')
        .replaceAll(')', '');
    statusData.refresh();
    _pagingAllOrderController.itemList = [];
    fetchAllOrderPage(1);
    // });
  }

  updateOrderStatus({required Order order}) async {
    var res = await OrderService.updateOrder(order);
    if (res) {
      // Find the index of the updated order
      int allOrderPagingIndex = _pagingAllOrderController.itemList
              ?.indexWhere((item) => item.id == order.id) ??
          -1;
      if (allOrderPagingIndex != -1) {
        _pagingAllOrderController.itemList?[allOrderPagingIndex] = order;
        _pagingAllOrderController.notifyListeners();
      }

      int newOrderPagingIndex = _pagingNewOrderController.itemList
              ?.indexWhere((item) => item.id == order.id) ??
          -1;
      if (newOrderPagingIndex != -1) {
        _pagingNewOrderController.itemList?.removeAt(newOrderPagingIndex);
        _pagingOnGoingOrderController.itemList?.add(order);
        _pagingNewOrderController.notifyListeners();
      }

      int onGoingOrderOngoingIndex = _pagingOnGoingOrderController.itemList
              ?.indexWhere((item) => item.id == order.id) ??
          -1;
      if (onGoingOrderOngoingIndex != -1) {
        _pagingOnGoingOrderController.itemList?[onGoingOrderOngoingIndex] =
            order;
        if (order.orderStatus == StringConstant.orderCompleted) {
          _pagingOnGoingOrderController.itemList
              ?.removeAt(onGoingOrderOngoingIndex);
        }
        _pagingOnGoingOrderController.notifyListeners();
      }
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }
}
