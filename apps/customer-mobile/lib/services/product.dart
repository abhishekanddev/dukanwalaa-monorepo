import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/model/paging_response.dart';
import 'package:dukannwalaa/model/product.dart';
import 'package:dukannwalaa/services/api_service.dart';
import 'package:dukannwalaa/services/unified_session_service.dart';

class ProductService {
  static Future<PagingData> searchProducts({
    String? searchText,
    int? page,
    int? pageSize,
    String? categoryIds,
  }) async {
    try {
      final vendorId = UserConstant.currentVendor.id;
      if (vendorId == null || vendorId.isEmpty) {
        return _createEmptyPagingData();
      }
      if (!UnifiedSessionService.to.isLoggedIn) {
        final sf = await UnifiedSessionService.to.fetchPublicStorefront(vendorId);
        if (sf != null && sf['products'] is List) {
          var all = (sf['products'] as List)
              .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          if (searchText != null && searchText.trim().isNotEmpty) {
            final q = searchText.trim().toLowerCase();
            all = all
                .where((p) => (p.name ?? '').toLowerCase().contains(q))
                .toList();
          }
          if (categoryIds != null && categoryIds.trim().isNotEmpty) {
            all = all
                .where((p) => (p.categoryIds ?? []).contains(categoryIds.trim()))
                .toList();
          }
          final pSize = pageSize ?? 10;
          final pNum = page ?? 1;
          final start = (pNum - 1) * pSize;
          final slice = start >= all.length
              ? <Product>[]
              : all.sublist(start, (start + pSize).clamp(0, all.length));
          return PagingData(
            filters: Filters(
              categoryIds: categoryIds ?? '',
              isActive: true,
              maxPrice: 0,
              minPrice: 0,
              search: searchText ?? '',
            ),
            metadata: Metadata(
              currentPage: pNum,
              hasNextPage: (start + pSize) < all.length,
              hasPrevPage: pNum > 1,
              itemsPerPage: pSize,
              totalItems: all.length,
              totalPages: (all.length / pSize).ceil(),
            ),
            data: slice,
          );
        }
      }
      final res = await ApiService.instance.getRequest(
        endpoint: 'product/list',
        queryParams: {
          'categoryIds': categoryIds,
          'vendorId': vendorId,
          'search': searchText,
          'page': page,
          'limit': pageSize,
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
