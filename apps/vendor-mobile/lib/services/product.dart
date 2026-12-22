import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/model/categories.dart';
import 'package:vendor/model/dashboard_items.dart';
import 'package:vendor/model/paging_response.dart';
import 'package:vendor/model/product.dart';
import 'package:vendor/services/api_service.dart';
import 'package:vendor/utils/cache_manager.dart';

class ProductService {
  static Future<PagingProductData> searchProducts(
      {String? searchText,
      int? page,
      int? pageSize,
      String? categoryIds,
      forceRefresh = false}) async {
    try {
      final res = await ApiService.instance.getRequest(
        forceRefresh: (page == 1),
        endpoint: 'product/list/vendor',
        queryParams: {
          'categoryIds': categoryIds,
          'search': searchText,
          'page': page,
          'limit': pageSize,
        },
      );
      var data = res['data'];
      if (data == null) {
        return _createEmptyPagingData();
      }

      // Handle case where response might be a Map or List
      if (data is Map<String, dynamic>) {
        return PagingProductData.fromJson(data);
      } else if (data is List) {
        // If response is a list, create a default PagingData with the list as data
        return PagingProductData(
          filters: ProductFilters(
            categoryIds: categoryIds ?? '',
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

  static PagingProductData _createEmptyPagingData() {
    return PagingProductData(
      filters: ProductFilters(
        categoryIds: '',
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

  static Future<bool> createProduct(Product product) async {
    try {
      var res = await ApiService.instance
          .postRequest(endpoint: 'product', data: product.toJson());
      return res != null;
    } catch (e) {
      showSnackBar(e);
      return false;
    }
  }

  static Future<bool> editProduct(Product product) async {
    try {
      var res = await ApiService.instance
          .putRequest(endpoint: 'product', data: product.toJson());
      return res['status'];
    } catch (e) {
      showSnackBar(e);
      return false;
    }
  }

  static Future<bool> updateProductAvailability(String id, bool status) async {
    try {
      var res = await ApiService.instance.putRequest(
          endpoint: 'product/updateStatus',
          data: {'productId': id, 'isActive': status});
      return res['status'];
    } catch (e) {
      showSnackBar(e);
      return false;
    }
  }

  static Future<bool> deleteProduct(String id) async {
    try {
      await ApiService.instance.deleteRequest(
        endpoint: 'product/$id',
      );
      return true;
    } catch (e) {
      showSnackBar(e);
      return false;
    }
  }

  static Future<Product> getProductFromId({required String pid}) async {
    try {
      final res = await ApiService.instance.getRequest(
        endpoint: 'product/id/$pid',
        queryParams: {
          'vendorId': CacheManager().readString(key: CacheManager.vendorId),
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

  static Future<Categories> getCategories({isForced = false}) async {
    try {
      Categories categories = Categories();
      final res = await ApiService.instance.getRequest(
          forceRefresh: isForced,
          endpoint:
              'category/${CacheManager().readString(key: CacheManager.vendorId)}');
      List<dynamic> jsonList = res['data'];
      var categoryList = jsonList.map((e) => Category.fromJson(e)).toList();
      categories.categories = categoryList;
      CacheManager().writeCategories(categories);
      return categories;
    } catch (e) {
      return Categories();
    }
  }

  static Future<bool> createCategory(Map<String, dynamic> category) async {
    try {
      await ApiService.instance
          .postRequest(data: category, endpoint: 'category');
      return true;
    } catch (e) {
      showSnackBar(e);
      return false;
    }
  }

  static Future<bool> editCategory(
      Map<String, dynamic> category, String? categoryId) async {
    try {
      await ApiService.instance
          .putRequest(data: category, endpoint: 'category/$categoryId');
      return true;
    } catch (e) {
      showSnackBar(e);
      return false;
    }
  }

  static Future<bool> deleteCategory(String categoryId) async {
    try {
      await ApiService.instance.deleteRequest(endpoint: 'category/$categoryId');
      return true;
    } catch (e) {
      showSnackBar(e);
      return false;
    }
  }

  //Dashboard Products
  static Future<List<DashboardProduct>> getDashboardProducts(isForced) async {
    try {
      String? vendorId = CacheManager().readString(key: CacheManager.vendorId);
      var res = await ApiService.instance
          .getRequest(endpoint: 'dashboard/$vendorId', forceRefresh: isForced);
      List<dynamic> jsonList = res['data'];
      return jsonList.map((e) => DashboardProduct.fromJson(e)).toList();
    } catch (e) {
      showSnackBar('Unable to load products. Please try again later.');
      return [];
    }
  }

  //Insert Dashboard Product
  static Future<bool> createDashboard(DashboardProduct dashboardProduct) async {
    try {
      await ApiService.instance
          .postRequest(data: dashboardProduct.toJson(), endpoint: 'dashboard');
      return true;
    } catch (e) {
      showSnackBar(e);
      return false;
    }
  }

  static Future<bool> editDashboard(
      DashboardProduct dashboardProduct, String? id) async {
    try {
      await ApiService.instance
          .putRequest(data: dashboardProduct.toJson(), endpoint: 'dashboard');
      return true;
    } catch (e) {
      showSnackBar(e);
      return false;
    }
  }

  static Future<bool> deleteDashboardProduct(String id) async {
    try {
      await ApiService.instance.deleteRequest(
        endpoint: 'dashboard/$id',
      );
      return true;
    } catch (e) {
      showSnackBar(e);
      return false;
    }
  }
}
