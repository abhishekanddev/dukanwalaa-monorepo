import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/model/categories.dart';
import 'package:vendor/services/product.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/utility.dart';

class AddCategoryController extends GetxController {
  TextEditingController categoryNameText = TextEditingController();
  bool isEdit = false;

  RxString categoryImage = ''.obs;
  RxBool isLoading = false.obs;

  late Category category;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      category = Get.arguments;
      isEdit = true;
      categoryImage.value = category.imageUrl ?? '';
      categoryNameText.text = category.name ?? '';
    }
  }

  Future<void> createCategory() async {
    if (categoryNameText.text.isBlank == true) {
      hideKeyboard();
      showSnackBar('Please enter category name');
      return;
    } else if (categoryImage.isEmpty) {
      hideKeyboard();
      showSnackBar('Please upload category image');
      return;
    } else {
      isLoading = true.obs;
      Map<String, dynamic> categoryMap = {
        'vendorId': CacheManager().readString(key: CacheManager.vendorId),
        'name': categoryNameText.text,
        'imageUrl': categoryImage.value,
        'isActive': isEdit ? category.isActive : true,
      };
      bool res = false;
      if (isEdit) {
        res = await ProductService.editCategory(categoryMap, category.id);
      } else {
        res = await ProductService.createCategory(categoryMap);
      }
      if (res) {
        Get.back(result: true);
      }
      isLoading = false.obs;
    }
  }
}
