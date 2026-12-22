import 'package:dukannwalaa/model/order.dart';

class PagingOrderData {
  final Metadata metadata;
  final List<Order> data;

  PagingOrderData({required this.metadata, required this.data});

  factory PagingOrderData.fromJson(Map<String, dynamic> json) {
    return PagingOrderData(
      metadata: Metadata.fromJson(json['metadata']),
      data: json['data'].map<Order>((e) => Order.fromJson(e)).toList(),
    );
  }
}

class OrderFilters {
  final String search;

  OrderFilters({required this.search});

  factory OrderFilters.fromJson(Map<String, dynamic> json) {
    return OrderFilters(search: json['search']);
  }
}

class Metadata {
  final int currentPage;
  final bool hasNextPage;
  final bool hasPrevPage;
  final int itemsPerPage;
  final int totalItems;
  final int totalPages;

  Metadata(
      {required this.currentPage,
      required this.hasNextPage,
      required this.hasPrevPage,
      required this.itemsPerPage,
      required this.totalItems,
      required this.totalPages});

  factory Metadata.fromJson(Map<String, dynamic> json) {
    return Metadata(
      currentPage: json['currentPage'],
      hasNextPage: json['hasNextPage'],
      hasPrevPage: json['hasPrevPage'],
      itemsPerPage: json['itemsPerPage'],
      totalItems: json['totalItems'],
      totalPages: json['totalPages'],
    );
  }
}
