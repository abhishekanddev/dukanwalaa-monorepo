import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/banner.dart';
import 'package:dukannwalaa/model/categories.dart';
import 'package:dukannwalaa/model/dashboard_items.dart';
import 'package:dukannwalaa/services/api_service.dart';
import 'package:dukannwalaa/services/unified_session_service.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/utility.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;

class DashboardService {
  static final _cacheManager = CacheManager();

  static Future<Categories> getCategories() async {
    // Check cache first
    String? vendorId = UserConstant.currentVendor.id;
    if (_cacheManager.isCacheValid()) {
      final cachedCategories = _cacheManager.readCategories();
      //fetch category based on vendor id from cache

      if (cachedCategories != null && cachedCategories.categories != null) {
        List<Category> currentCategories = cachedCategories.categories!
            .where((element) => element.vendorId == vendorId)
            .toList();
        if (currentCategories.isNotEmpty) {
          return Categories(categories: currentCategories);
        }
      }
    }

    Categories categories = Categories();
    try {
      String? vendorId = UserConstant.currentVendor.id;
      if (vendorId == null || vendorId.isEmpty) return categories;
      if (!UnifiedSessionService.to.isLoggedIn) {
        final sf = await UnifiedSessionService.to.fetchPublicStorefront(vendorId);
        if (sf != null && sf['categories'] is List) {
          final list = (sf['categories'] as List)
              .map((e) => Category.fromJson(Map<String, dynamic>.from(e)))
              .where((e) => e.isActive != false)
              .toList();
          categories.categories = list;
          await _cacheManager.writeCategories(categories);
          return categories;
        }
      }
      var res =
          await ApiService.instance.getRequest(endpoint: 'category/$vendorId');
      if (res == null || res['data'] == null) {
        return Categories();
      }
      List<dynamic> jsonList = res['data'];
      var categoryList = jsonList.map((e) => Category.fromJson(e)).toList();
      categoryList.removeWhere((element) => element.isActive == false);
      categories.categories = categoryList;

      // Cache the categories
      await _cacheManager.writeCategories(categories);

      // Start image caching in background
      _cacheImagesInBackground(categories);
    } catch (e) {
      kPrint('Error fetching categories: $e');
      // If error occurs and we have cached data, return it
      final cachedCategories = _cacheManager.readCategories();
      if (cachedCategories != null && cachedCategories.categories != null) {
        List<Category> currentCategories = cachedCategories.categories!
            .where((element) => element.vendorId == vendorId)
            .toList();
        if (currentCategories.isNotEmpty) {
          showSnackBar('Unable to load categories. Please try again later.');
          return Categories(categories: currentCategories);
        }
      }

      rethrow;
    }
    return categories;
  }

  static void _cacheImagesInBackground(Categories categories) {
    if (categories.categories == null) return;

    // Process images in batches to avoid overwhelming the system
    const int batchSize = 3;
    final List<Category> categoriesToProcess = [...categories.categories!];

    Future<void> processBatch() async {
      if (categoriesToProcess.isEmpty) return;

      final batch = categoriesToProcess.take(batchSize).toList();
      categoriesToProcess.removeRange(0, batch.length);

      await Future.wait(
        batch.map((category) async {
          if (category.imageUrl != null && category.id != null) {
            try {
              // Check if image is already cached
              if (!await _cacheManager.categoryImageExists(category.id!)) {
                final response = await http
                    .get(Uri.parse(category.imageUrl!))
                    .timeout(const Duration(seconds: 10));
                if (response.statusCode == 200) {
                  await _cacheManager.saveCategoryImageToFile(
                    category.id!,
                    response.bodyBytes,
                  );
                }
              }
            } catch (e) {
              kPrint('Failed to cache image for category ${category.id}: $e');
            }
          }
        }),
      );

      // Process next batch if there are more images
      if (categoriesToProcess.isNotEmpty) {
        await Future.delayed(const Duration(milliseconds: 100));
        await processBatch();
      }
    }

    // Start processing the first batch
    processBatch().catchError((error) {
      kPrint('Error in background image caching: $error');
    });
  }

  static Future<List<DashboardProduct>> getDashboardProducts() async {
    // Check cache first
    if (_cacheManager.isCacheValid()) {
      final List<DashboardProduct>? cachedProducts =
          _cacheManager.readDashboardProducts();
      if (cachedProducts != null) {
        var vendorId = UserConstant.currentVendor.id;
        if (cachedProducts.isNotEmpty) {
          List<DashboardProduct> currentProducts = cachedProducts
              .where((element) => element.vendorId == vendorId)
              .toList();
          if (currentProducts.isNotEmpty) {
            return currentProducts;
          }
        }
      }
    }

    List<DashboardProduct> dashboardProducts = <DashboardProduct>[];
    try {
      String? vendorId = UserConstant.currentVendor.id;
      if (vendorId == null || vendorId.isEmpty) return dashboardProducts;
      if (!UnifiedSessionService.to.isLoggedIn) {
        final sf = await UnifiedSessionService.to.fetchPublicStorefront(vendorId);
        if (sf != null && sf['dashboards'] is List) {
          dashboardProducts = (sf['dashboards'] as List)
              .map((e) => DashboardProduct.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          await _cacheManager.writeDashboardProducts(dashboardProducts);
          return dashboardProducts;
        }
      }
      var res =
          await ApiService.instance.getRequest(endpoint: 'dashboard/$vendorId');
      List<dynamic> jsonList = res['data'];
      dashboardProducts =
          jsonList.map((e) => DashboardProduct.fromJson(e)).toList();

      // Cache the dashboard products
      await _cacheManager.writeDashboardProducts(dashboardProducts);
    } catch (e) {
      kPrint('Error fetching dashboard products: $e');
      final cachedProducts = _cacheManager.readDashboardProducts();
      if (cachedProducts != null) {
        return [];
      } else {
        return [];
      }
    }
    return dashboardProducts;
  }

  static Future<List<Banner>> getBanners({forceRefresh}) async {
    List<Banner> banners = <Banner>[];
    try {
      String? vendorId = UserConstant.currentVendor.id;
      if (vendorId == null || vendorId.isEmpty) return banners;
      if (!UnifiedSessionService.to.isLoggedIn) {
        final sf = await UnifiedSessionService.to.fetchPublicStorefront(vendorId);
        if (sf != null && sf['banners'] is List) {
          return (sf['banners'] as List)
              .map((e) => Banner.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
      var res = await ApiService.instance
          .getRequest(endpoint: 'banner/$vendorId', forceRefresh: forceRefresh);
      List<dynamic> jsonList = res['data'];
      banners = jsonList.map((e) => Banner.fromJson(e)).toList();
    } catch (e) {
      kPrint('Error fetching banners: $e');
      // showSnackBar('Unable to load banners. Please try again later.');
    }
    return banners;
  }

  static Future<void> clearCache() async {
    await _cacheManager.clearCache();
  }

  static Future<String?> getCategoryImagePath(String categoryId) async {
    if (await _cacheManager.categoryImageExists(categoryId)) {
      return await _cacheManager.getCategoryImagePath(categoryId);
    }
    return null;
  }
}
