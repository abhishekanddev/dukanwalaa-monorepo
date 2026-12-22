import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/model/order.dart';
import 'package:vendor/model/paging_response.dart';
import 'package:vendor/services/api_service.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/string_constant.dart';
import 'package:vendor/utils/utility.dart';

class OrderService {
  static Future<Order> placeOrder(Order order) async {
    try {
      var res = await ApiService.instance
          .postRequest(endpoint: 'order/create', data: order.toJson());
      return Order.fromJson(res['data']);
    } catch (e) {
      showSnackBar(e);
      return Order();
    }
  }

  static Future<PagingOrderData> fetchOrders({
    String? searchText,
    int? page,
    int? pageSize,
    String orderStatus = '',
  }) async {
    try {
      final res = await ApiService.instance.getRequest(
        endpoint: 'order/vendor/list',
        forceRefresh: true,
        queryParams: {
          if (orderStatus.isNotEmpty) 'orderStatus': orderStatus,
          'page': page,
          'limit': pageSize,
        },
      );
      var data = res['data'];
      if (data == null) {
        return _createEmptyPagingOrderData();
      }

      // Handle case where response might be a Map or List
      if (data is Map<String, dynamic>) {
        return PagingOrderData.fromJson(data);
      } else if (data is List) {
        // If response is a list, create a default PagingData with the list as data
        return PagingOrderData(
          // filters: OrderFilters(search: orderStatus.toString()),
          metadata: Metadata(
            currentPage: page ?? 1,
            hasNextPage: data.length >= (pageSize ?? 10),
            hasPrevPage: (page ?? 1) > 1,
            itemsPerPage: pageSize ?? 10,
            totalItems: data.length,
            totalPages: (data.length / (pageSize ?? 10)).ceil(),
          ),
          data: res.map<Order>((e) => Order.fromJson(e)).toList(),
        );
      }

      // If response is neither Map nor List, return empty PagingData
      return _createEmptyPagingOrderData();
    } catch (e) {
      return _createEmptyPagingOrderData();
    }
  }

  static PagingOrderData _createEmptyPagingOrderData() {
    return PagingOrderData(
      // filters: OrderFilters(
      //   search: '',
      // ),
      metadata: Metadata(
        currentPage: 1,
        hasNextPage: false,
        hasPrevPage: false,
        itemsPerPage: 0,
        totalItems: 0,
        totalPages: 0,
      ),
      data: [],
    );
  }

  static Future<bool> updateOrder(Order order) async{
    try {
      var res = await ApiService.instance.postRequest(endpoint: 'order/vendor/update', data: {
        "orderId": order.id,
        "orderStatus": order.orderStatus,
        "reason": order.reason,

      });
      return res['status'] ==true;
    } catch (e) {
     showSnackBar(e);
    }
    return false;
  }

  static Future<Order> getOrderById(String id) async {
    try {
      var res = await ApiService.instance.getRequest(endpoint: 'order/$id');
      return Order.fromJson(res['data']);
    } catch (e) {
      showSnackBar(e);
      return Order();
    }
  }
}
