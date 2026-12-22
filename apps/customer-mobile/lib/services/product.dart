import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/model/paging_response.dart';
import 'package:dukannwalaa/model/product.dart';
import 'package:dukannwalaa/services/api_service.dart';

class ProductService {
  static Future<PagingData> searchProducts({
    String? searchText,
    int? page,
    int? pageSize,
    String? categoryIds,
  }) async {
    try {
      final res = await ApiService.instance.getRequest(
        endpoint: 'product/list',
        queryParams: {
          'categoryIds': categoryIds,
          'vendorId': UserConstant.currentVendor.id,
          'search': searchText,
          'page': page,
          'pageSize': pageSize,
        },
      );
      var data = res['data'];
      if (data == null) {
        return _createEmptyPagingData();
      }

      // Handle case where response might be a Map or List
      if (data is Map<String, dynamic>) {
        return PagingData.fromJson(data);
      } else if (data is List) {
        // If response is a list, create a default PagingData with the list as data
        return PagingData(
          filters: Filters(
            categoryIds: categoryIds ?? '',
            isActive: true,
            maxPrice: 0,
            minPrice: 0,
            search: searchText ?? '',
          ),
          metadata: Metadata(
            currentPage: page ?? 1,
            hasNextPage: data.length >= (pageSize ?? 10),
            hasPrevPage: (page ?? 1) > 1,
            itemsPerPage: pageSize ?? 10,
            totalItems: data.length,
            totalPages: (data.length / (pageSize ?? 10)).ceil(),
          ),
          data: res.map<Product>((e) => Product.fromJson(e)).toList(),
        );
      }

      // If response is neither Map nor List, return empty PagingData
      return _createEmptyPagingData();
    } catch (e) {
      return _createEmptyPagingData();
    }
  }

  static PagingData _createEmptyPagingData() {
    return PagingData(
      filters: Filters(
        categoryIds: '',
        isActive: true,
        maxPrice: 0,
        minPrice: 0,
        search: '',
      ),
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

  static Future<Product> getProductFromId({required String pid}) async {
    try {
      final res = await ApiService.instance.getRequest(
        endpoint: 'product/id/$pid',
        queryParams: {
          'vendorId': UserConstant.currentVendor.id,
        },
      );
      var data = res['data'];
      if (data != null && data is Map<String, dynamic>) {
        return Product.fromJson(data);
      }
      return Product();
    } catch (e) {
      return Product();
    }
  }
}
