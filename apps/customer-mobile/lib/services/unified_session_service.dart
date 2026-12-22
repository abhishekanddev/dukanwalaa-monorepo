import 'package:dio/dio.dart';
import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/services/api_service.dart';
import 'package:dukannwalaa/services/request_manager.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:get/get.dart';

/// Holds the unified Buyer + Seller session state and bridges both API contexts
/// under one login without losing the active Customer session.
class UnifiedSessionService extends GetxController {
  static UnifiedSessionService get to => Get.isRegistered<UnifiedSessionService>()
      ? Get.find<UnifiedSessionService>()
      : Get.put(UnifiedSessionService(), permanent: true);

  static const String _sellerTokenKey = 'unifiedSellerToken';
  static const String _sellerVendorKey = 'unifiedSellerVendor';

  final RxBool isSellerMode = false.obs;
  final RxBool hasStore = false.obs;
  final RxBool isSyncing = false.obs;
  final RxString sellerToken = ''.obs;
  final Rxn<Vendor> linkedVendor = Rxn<Vendor>();

  /// Public nearby store cards from `GET /storefront/nearby` (contains `vendor`, `distanceKm`, `productCount`, `categoryNames`).
  final RxList<Map<String, dynamic>> nearbyStoreCards = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _restoreCachedSellerSession();
  }

  void _restoreCachedSellerSession() {
    final cache = CacheManager();
    final cachedTok = cache.readString(key: _sellerTokenKey);
    if (cachedTok != null && cachedTok.isNotEmpty) {
      sellerToken.value = cachedTok;
    }
    final rawVendor = cache.getStorage.read(_sellerVendorKey);
    if (rawVendor is Map) {
      linkedVendor.value = Vendor.fromJson(Map<String, dynamic>.from(rawVendor));
      hasStore.value = linkedVendor.value?.id?.isNotEmpty ?? false;
    }
  }

  bool get isLoggedIn {
    final tok = CacheManager().readString(key: CacheManager.authToken);
    return tok != null && tok.isNotEmpty;
  }

  Future<void> clearSellerSession() async {
    isSellerMode.value = false;
    hasStore.value = false;
    sellerToken.value = '';
    linkedVendor.value = null;
    await CacheManager().removeData(_sellerTokenKey);
    await CacheManager().removeData(_sellerVendorKey);
  }

  /// Resolves both customer and linked store (if email/mobile matches `vendors`) under one login.
  Future<void> syncUnifiedAccount() async {
    if (!isLoggedIn) return;
    isSyncing.value = true;
    try {
      final res = await ApiService.instance.getRequest(
        endpoint: 'auth/unified/profile',
        forceRefresh: true,
      );
      if (res is Map && res['status'] == true && res['data'] is Map) {
        final data = Map<String, dynamic>.from(res['data']);
        final storeExists = data['hasStore'] == true;
        hasStore.value = storeExists;
        if (storeExists && data['vendor'] is Map) {
          final vendorMap = Map<String, dynamic>.from(data['vendor']);
          linkedVendor.value = Vendor.fromJson(vendorMap);
          await CacheManager().getStorage.write(_sellerVendorKey, vendorMap);
          final tok = (data['vendorToken'] ?? '').toString();
          if (tok.isNotEmpty) {
            sellerToken.value = tok;
            await CacheManager().writeString(key: _sellerTokenKey, value: tok);
          }
        }
      }
    } catch (e) {
      kPrint('Unified account sync error: $e');
    } finally {
      isSyncing.value = false;
    }
  }

  /// Switches to Seller Studio (`targetRole: SELLER`), resolving or refreshing seller JWT.
  Future<bool> switchToSellerMode() async {
    if (!isLoggedIn) return false;
    try {
      final res = await ApiService.instance.postRequest(
        endpoint: 'auth/unified/switch-role',
        data: {'targetRole': 'SELLER'},
      );
      if (res is Map && res['status'] == true && res['data'] is Map) {
        final data = Map<String, dynamic>.from(res['data']);
        final tok = (data['token'] ?? '').toString();
        if (tok.isNotEmpty) {
          sellerToken.value = tok;
          await CacheManager().writeString(key: _sellerTokenKey, value: tok);
        }
        if (data['vendor'] is Map) {
          final vMap = Map<String, dynamic>.from(data['vendor']);
          linkedVendor.value = Vendor.fromJson(vMap);
          await CacheManager().getStorage.write(_sellerVendorKey, vMap);
        }
        hasStore.value = true;
        isSellerMode.value = true;
        return true;
      }
    } catch (e) {
      kPrint('Switch to seller error: $e');
    }
    return false;
  }

  void switchToBuyerMode() {
    isSellerMode.value = false;
  }

  /// Creates a new store linked to the currently signed-in Buyer inside the unified app.
  Future<bool> createUnifiedStore({
    required String businessName,
    required String businessAddress,
    int pincode = 241126,
    String mobile = '',
    double latitude = 27.1667,
    double longitude = 80.3500,
  }) async {
    try {
      final res = await ApiService.instance.postRequest(
        endpoint: 'auth/unified/create-store',
        data: {
          'businessName': businessName,
          'businessAddress': businessAddress,
          'businessPinCode': pincode,
          'mobile': mobile,
          'latitude': latitude,
          'longitude': longitude,
        },
      );
      if (res is Map && res['status'] == true && res['data'] is Map) {
        final data = Map<String, dynamic>.from(res['data']);
        if (data['vendor'] is Map) {
          final vMap = Map<String, dynamic>.from(data['vendor']);
          linkedVendor.value = Vendor.fromJson(vMap);
          await CacheManager().getStorage.write(_sellerVendorKey, vMap);
        }
        final tok = (data['token'] ?? '').toString();
        if (tok.isNotEmpty) {
          sellerToken.value = tok;
          await CacheManager().writeString(key: _sellerTokenKey, value: tok);
        }
        hasStore.value = true;
        isSellerMode.value = true;
        return true;
      }
    } catch (e) {
      kPrint('Create unified store error: $e');
    }
    return false;
  }

  /// Fetches active local stores publicly (works for both Guests and Signed-In Buyers).
  Future<List<Vendor>> fetchPublicNearbyStores({
    double lat = 27.1667,
    double lng = 80.3500,
    int? pincode,
  }) async {
    try {
      final res = await ApiService.instance.getRequest(
        endpoint: 'storefront/nearby',
        forceRefresh: true,
        queryParams: {
          'lat': lat,
          'lng': lng,
          if (pincode != null && pincode > 0) 'pincode': pincode,
        },
      );
      if (res is Map && res['data'] is List) {
        final list = (res['data'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        nearbyStoreCards.value = list;
        final vendors = <Vendor>[];
        for (final card in list) {
          if (card['vendor'] is Map) {
            vendors.add(Vendor.fromJson(Map<String, dynamic>.from(card['vendor'])));
          }
        }
        UserConstant.localVendors.value = vendors;
        return vendors;
      }
    } catch (e) {
      kPrint('Public nearby stores error: $e');
    }
    return [];
  }

  Future<Map<String, dynamic>?> fetchPublicStorefront(String vendorId) async {
    try {
      final res = await ApiService.instance.getRequest(
        endpoint: 'storefront/$vendorId',
        forceRefresh: true,
      );
      if (res is Map && res['status'] == true && res['data'] is Map) {
        return Map<String, dynamic>.from(res['data']);
      }
    } catch (e) {
      kPrint('Public storefront error: $e');
    }
    return null;
  }

  Future<dynamic> _sellerRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
  }) async {
    final tok = sellerToken.value;
    ApiService.instance;
    final res = await RequestManager().dio.request(
          endpoint,
          data: data,
          queryParameters: queryParams,
          options: Options(
            method: method,
            headers: {
              'Content-Type': 'application/json',
              if (tok.isNotEmpty) 'Authorization': 'Bearer $tok',
            },
          ),
        );
    return res.data;
  }

  // ---------------------------------------------------------------------------
  // SELLER STUDIO APIs (authenticated via seller JWT header)
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> fetchSellerDashboard() async {
    try {
      final res = await _sellerRequest('GET', 'vendor/dashboard');
      if (res is Map && res['data'] is Map) {
        return Map<String, dynamic>.from(res['data']);
      }
    } catch (e) {
      kPrint('Seller dashboard error: $e');
    }
    return {};
  }

  Future<bool> updateStoreOpenStatus(bool open, {String reason = ''}) async {
    try {
      final res = await _sellerRequest(
        'POST',
        'vendor/updateStoreStatus',
        data: {'isStoreOpen': open, 'closureReason': reason},
      );
      if (res is Map && res['status'] == true) {
        if (linkedVendor.value != null) {
          linkedVendor.value!.isStoreOpen = open;
          linkedVendor.refresh();
          await CacheManager().getStorage.write(
                _sellerVendorKey,
                linkedVendor.value!.toJson(),
              );
        }
        return true;
      }
    } catch (e) {
      kPrint('Update store status error: $e');
    }
    return false;
  }

  Future<List<Map<String, dynamic>>> fetchSellerOrders({
    String orderStatus = '',
    int page = 1,
    int limit = 25,
  }) async {
    try {
      final res = await _sellerRequest(
        'GET',
        'order/vendor/list',
        queryParams: {
          if (orderStatus.isNotEmpty && orderStatus != 'ALL')
            'orderStatus': orderStatus,
          'page': page,
          'limit': limit,
        },
      );
      if (res is Map && res['data'] is Map && res['data']['data'] is List) {
        return (res['data']['data'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      if (res is Map && res['data'] is List) {
        return (res['data'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (e) {
      kPrint('Fetch seller orders error: $e');
    }
    return [];
  }

  Future<bool> updateSellerOrderStatus(
    String orderId,
    String orderStatus, {
    String reason = '',
  }) async {
    try {
      final res = await _sellerRequest(
        'POST',
        'order/vendor/update',
        data: {
          'orderId': orderId,
          'orderStatus': orderStatus,
          if (reason.isNotEmpty) 'reason': reason,
        },
      );
      return res is Map && res['status'] == true;
    } catch (e) {
      kPrint('Update seller order error: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchSellerProducts({
    String search = '',
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final res = await _sellerRequest(
        'GET',
        'product/list/vendor',
        queryParams: {
          if (search.isNotEmpty) 'search': search,
          'page': page,
          'limit': limit,
        },
      );
      if (res is Map && res['data'] is Map && res['data']['products'] is List) {
        return (res['data']['products'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (e) {
      kPrint('Fetch seller products error: $e');
    }
    return [];
  }

  Future<bool> createSellerProduct({
    required String name,
    required String price,
    required String discountPrice,
    required int stock,
    String unit = '1 Piece',
    String description = '',
    List<String>? categoryIds,
    String imageUrl = '',
  }) async {
    try {
      final img = imageUrl.isNotEmpty
          ? imageUrl
          : 'https://placehold.co/600x600/059669/ffffff/png?text=${Uri.encodeComponent(name)}';
      final res = await _sellerRequest(
        'POST',
        'product',
        data: {
          'name': name,
          'price': price,
          'discountPrice': discountPrice,
          'stock': stock,
          'unit': unit,
          'description': description,
          'categoryIds': categoryIds ?? [],
          'images': [img],
          'mainImageUrl': img,
          'taxRate': 18,
          'productType': 'ECOMMERCE',
        },
      );
      return res is Map && res['status'] == true;
    } catch (e) {
      kPrint('Create seller product error: $e');
      return false;
    }
  }

  Future<bool> toggleSellerProductStatus(String productId, bool isActive) async {
    try {
      final res = await _sellerRequest(
        'PUT',
        'product/updateStatus',
        data: {'productId': productId, 'isActive': isActive},
      );
      return res is Map && res['status'] == true;
    } catch (e) {
      kPrint('Toggle seller product error: $e');
      return false;
    }
  }

  Future<bool> createSellerCategory(String name) async {
    try {
      final img =
          'https://placehold.co/600x600/0f172a/ffffff/png?text=${Uri.encodeComponent(name)}';
      final res = await _sellerRequest(
        'POST',
        'category',
        data: {'name': name, 'imageUrl': img},
      );
      return res is Map && res['status'] == true;
    } catch (e) {
      kPrint('Create seller category error: $e');
      return false;
    }
  }
}
