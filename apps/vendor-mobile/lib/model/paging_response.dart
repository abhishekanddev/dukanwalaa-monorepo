import 'package:vendor/model/order.dart';
import 'package:vendor/model/product.dart';

class PagingProductData {
  final ProductFilters filters;
  final Metadata metadata;
  final List<Product> data;

  PagingProductData(
      {required this.filters, required this.metadata, required this.data});

  factory PagingProductData.fromJson(Map<String, dynamic> json) {
    return PagingProductData(
      filters: ProductFilters.fromJson(json['filters']),
      metadata: Metadata.fromJson(json['metadata']),
      data: json['products'].map<Product>((e) => Product.fromJson(e)).toList(),
    );
  }
}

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

class ProductFilters {
  final String categoryIds;
  final double maxPrice;
  final double minPrice;
  final String search;

  ProductFilters(
      {required this.categoryIds,
      required this.maxPrice,
      required this.minPrice,
      required this.search});

  factory ProductFilters.fromJson(Map<String, dynamic> json) {
    return ProductFilters(
      categoryIds: json['categoryIds'],
      maxPrice: json['maxPrice'].toDouble(),
      minPrice: json['minPrice'].toDouble(),
      search: json['search'] ?? '',
    );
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
