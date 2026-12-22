import 'dart:io';

import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/model/categories.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/model/dashboard_items.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';

class CacheManager {
  final getStorage = GetStorage();

  static const customerModel = 'customerModel';
  static const vendorModel = 'vendorModel';
  static const authToken = 'authToken';
  static const categories = 'categories';
  static const dashboardProducts = 'dashboardProducts';
  static const lastCacheTimestamp = 'lastCacheTimestamp';
  static const nearbyVendors = 'nearbyVendors';

  // Cache duration in hours
  static const cacheDuration = 24;

  writeString({required String key, required String? value}) async =>
      await getStorage.write(key, value);

  String? readString({required String key}) => getStorage.read<String>(key);

  bool hasData(String value) => getStorage.hasData(value);

  removeData(key) async => await getStorage.remove(key);

  Future<String> getCategoryImagePath(String categoryId) async {
    final appDir = await getApplicationDocumentsDirectory();
    return '${appDir.path}/category_images/$categoryId.jpg';
  }

  Future<void> saveCategoryImageToFile(
      String categoryId, List<int> imageBytes) async {
    try {
      final imagePath = await getCategoryImagePath(categoryId);
      final imageFile = File(imagePath);

      // Create directory if it doesn't exist
      if (!await imageFile.parent.exists()) {
        await imageFile.parent.create(recursive: true);
      }

      await imageFile.writeAsBytes(imageBytes);
      kPrint('Category image saved: $imagePath');
    } catch (e) {
      kPrint('Error saving category image: $e');
    }
  }

  Future<bool> categoryImageExists(String categoryId) async {
    try {
      final imagePath = await getCategoryImagePath(categoryId);
      return File(imagePath).exists();
    } catch (e) {
      kPrint('Error checking category image: $e');
      return false;
    }
  }

  Future<void> writeCategories(Categories categories) async {
    await getStorage.write(CacheManager.categories, categories.toJson());
    await getStorage.write(
        lastCacheTimestamp, DateTime.now().toIso8601String());
  }

  Categories? readCategories() {
    var res = getStorage.read(categories);
    if (res != null) {
      return Categories.fromJson(res);
    }
    return null;
  }

  Future<void> writeDashboardProducts(List<DashboardProduct> products) async {
    final productsJson = products.map((product) => product.toJson()).toList();
    await getStorage.write(CacheManager.dashboardProducts, productsJson);
    await getStorage.write(
        lastCacheTimestamp, DateTime.now().toIso8601String());
  }

  List<DashboardProduct>? readDashboardProducts() {
    var res = getStorage.read(dashboardProducts);
    if (res != null) {
      List<dynamic> jsonList = res;
      return jsonList.map((e) => DashboardProduct.fromJson(e)).toList();
    }
    return null;
  }

  bool isCacheValid() {
    final lastCache = getStorage.read<String>(lastCacheTimestamp);
    if (lastCache == null) return false;

    final lastCacheTime = DateTime.parse(lastCache);
    final difference = DateTime.now().difference(lastCacheTime).inHours;

    return difference < cacheDuration;
  }

  Future<void> clearCache() async {
    await removeData(lastCacheTimestamp);
    await removeData(categories);
    await removeData(dashboardProducts);

    // Clear category images
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final categoryImagesDir = Directory('${appDir.path}/category_images');
      if (await categoryImagesDir.exists()) {
        await categoryImagesDir.delete(recursive: true);
      }
    } catch (e) {
      kPrint('Error clearing category images: $e');
    }
  }

  writeUser(Customer? user) async {
    if (user == null) return;
    UserConstant.customer = user;
    await getStorage.write(customerModel, user.toJson());
  }

  Customer? readUser() {
    var res = getStorage.read(customerModel);
    if (res != null) {
      return Customer.fromJson(res);
    } else {
      return null;
    }
  }

  writeVendor(Vendor user) async {
    await getStorage.write(vendorModel, user.toJson());
  }

  Vendor? readVendor() {
    var res = getStorage.read(vendorModel);
    if (res != null) {
      return Vendor.fromJson(res);
    } else {
      return null;
    }
  }
}
