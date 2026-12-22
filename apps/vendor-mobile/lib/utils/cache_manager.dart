import 'dart:convert';
import 'dart:io';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vendor/exceptions/api_exceptions.dart';
import 'package:vendor/model/categories.dart';
import 'package:vendor/model/customer.dart';
import 'package:vendor/model/vendor.dart';
import 'package:vendor/services/product.dart';
import 'package:vendor/utils/utility.dart';

class CacheManager {
  final getStorage = GetStorage();

  static const vendorId = 'vendorId';
  static const vendorMobile = 'customerMobile';
  static const vendorModel = 'vendorModel';

  static const authToken = 'authToken';
  static const categories = 'categories';
  static const lastCacheTimestamp = 'lastCacheTimestamp';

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

  readCategoryNameById(String categoryId) => readCategories()?.categories?.firstWhere((element) => element.id == categoryId).name??'';


  bool isCacheValid() {
    final lastCache = getStorage.read<String>(lastCacheTimestamp);
    if (lastCache == null) return false;

    final lastCacheTime = DateTime.parse(lastCache);
    final difference = DateTime.now().difference(lastCacheTime).inHours;

    return difference < cacheDuration;
  }

  Future<void> clearCache() async {
    await removeData(categories);
    await removeData(lastCacheTimestamp);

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
