import 'package:dukannwalaa/model/product.dart';

class PagingData {
  final Filters filters;
  final Metadata metadata;
  final List<Product> data;

  PagingData(
      {required this.filters, required this.metadata, required this.data});

  factory PagingData.fromJson(Map<String, dynamic> json) {
    return PagingData(
      filters: Filters.fromJson(json['filters']),
      metadata: Metadata.fromJson(json['metadata']),
      data: json['products'].map<Product>((e) => Product.fromJson(e)).toList(),
    );
  }
}

class Filters {
  final String categoryIds;
  final bool isActive;
  final double maxPrice;
  final double minPrice;
  final String search;

  Filters(
      {required this.categoryIds,
      required this.isActive,
      required this.maxPrice,
      required this.minPrice,
      required this.search});

  factory Filters.fromJson(Map<String, dynamic> json) {
    return Filters(
      categoryIds: json['categoryIds'],
      isActive: json['isActive'],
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
