import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:vendor/common/widgets/add_product.dart';
import 'package:vendor/model/categories.dart';
import 'package:vendor/model/dashboard_items.dart';
import 'package:vendor/model/paging_response.dart';
import 'package:vendor/model/product.dart';
import 'package:vendor/routes/routes.dart';
import 'package:vendor/services/product.dart';
import 'package:vendor/utils/alert_box.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/strings.dart';
import 'package:vendor/utils/utility.dart';

class ProductController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late TabController tabController;
  var isCategoryLoading = false.obs;
  var isDashboardProductsLoading = false.obs;

  var fabText = Strings.addProduct.obs;

  Categories categories = Categories(categories: []);
  RxList<DashboardProduct> dashboardProducts = <DashboardProduct>[].obs;

  static const _pageSize = 10; // Number of items per page
  final PagingController<int, Product> _pagingController =
      PagingController(firstPageKey: 1);

  PagingController<int, Product> get pagingController => _pagingController;

  @override
  void onInit() {
    super.onInit();
    tabController =
        TabController(length: 3, vsync: this); // Adjust length as needed
    tabController.addListener(
      () => fabText.value = tabController.index == 0
          ? Strings.addProduct
          : tabController.index == 1
              ? Strings.addCategory
              : Strings.addDashboard,
    );
    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });
    getCategories();
    getDashboardItems();
  }

  Future<void> _fetchPage(int pageKey) async {
    try {
      final PagingProductData response = await ProductService.searchProducts(
          page: pageKey, pageSize: _pageSize);

      final hasNextPage =
          response.metadata.hasNextPage; // Check if there are more items
      if (hasNextPage) {
        final nextPageKey = pageKey + 1;
        _pagingController.appendPage(response.data, nextPageKey);
      } else {
        _pagingController.appendLastPage(response.data);
      }
    } catch (error) {
      _pagingController.error = error;
    }
  }

  Future<void> getCategories({isForced = false}) async {
    try {
      isCategoryLoading.value = true;
      var result = await ProductService.getCategories(isForced: isForced);
      categories = result;
    } catch (e) {
      kPrint('Error loading categories: $e');
    } finally {
      isCategoryLoading.value = false;
    }
  }

  Future<void> toggleProductStatus(Product product, bool status) async {
    var res = await ProductService.updateProductAvailability(
        product.id ?? '', status);
    if (res) {
      product.isActive = status;
      final updatedItems = List<Product>.from(_pagingController.itemList ?? []);
      final index = updatedItems.indexWhere((item) => item.id == product.id);
      if (index != -1) {
        updatedItems[index] = product;
        _pagingController.itemList = updatedItems;
      }
    }
  }

  Future<void> toggleCategoryStatus(Category category, bool res) async {
    isCategoryLoading.value = true;
    category.isActive = res;
    await ProductService.editCategory({'isActive': res}, category.id);
    isCategoryLoading.value = false;
  }

  Future<void> handleCategoryMenuSelection(
      String value, String categoryId) async {
    switch (value) {
      case 'Delete':
        alertBoxConfirmation(yes: () async {
          var res = await ProductService.deleteCategory(categoryId);
          if (res) {
            categories.categories
                ?.removeWhere((element) => element.id == categoryId);
            isCategoryLoading.refresh();
          }
        });
        break;
      case 'Edit':
        onEditCategory(categoryId);
        break;
    }
  }

  onEditCategory(String categoryId) {
    Get.toNamed(Routes.addCategory,
        arguments: categories.categories?.firstWhere(
          (element) => element.id == categoryId,
        ))?.then(
      (value) => {if (value == true) getCategories(isForced: true)},
    );
  }

  Future<void> handleProductMenuSelection(String value, String id) async {
    switch (value) {
      case 'Delete':
        alertBoxConfirmation(yes: () async {
          var res = await ProductService.deleteProduct(id);
          if (res) {
            _pagingController.itemList
                ?.removeWhere((element) => element.id == id);
            _pagingController.notifyListeners();
          }
        });

        break;
      case 'Edit':
        onEditProduct(id);
        break;
    }
  }

  onEditProduct(String id) {
    Get.toNamed(Routes.addProduct,
        arguments: _pagingController.itemList?.firstWhere(
          (element) => element.id == id,
        ))?.then(
      (value) {
        if (value != null) {
          Product updatedProduct = value as Product;
          updatedProduct.mainImageUrl = value.images?.first ?? '';
          final updatedItems =
              List<Product>.from(_pagingController.itemList ?? []);
          final index = updatedItems.indexWhere((item) => item.id == id);
          if (index != -1) {
            updatedItems[index] = updatedProduct;
            _pagingController.itemList = updatedItems;
          }
        }
      },
    );
  }

  Future<void> getDashboardItems({isForced = false}) async {
    isDashboardProductsLoading.value = true;
    dashboardProducts.value =
        await ProductService.getDashboardProducts(isForced);
    isDashboardProductsLoading.value = false;
    update();
  }

  @override
  void onClose() {
    _pagingController.dispose(); // Dispose of the PagingController
    tabController.dispose();
    super.onClose();
  }

  updateProductCategory(Product product) async {
    RxList<Category> categoryList =
        CacheManager().readCategories()?.categories?.obs ?? RxList();
    RxList<Category> selectedCategories = RxList<Category>();
    selectedCategories.value = categoryList
        .where(
            (category) => product.categoryIds?.contains(category.id) ?? false)
        .toList();
    showCategorySelectionDialog(
      context: Get.context!,
      categories: categoryList,
      selectedCategoryIds: selectedCategories,
      onSelected: (List<Category> categories) async {
        product.categoryIds = categories
            .map((e) => e.id)
            .whereType<String>() // Filter out null values
            .toList();
        bool res = await ProductService.editProduct(product);
        if (res) {
          int index = _pagingController.itemList
                  ?.indexWhere((element) => element == product) ??
              0;
          _pagingController.itemList?[index] = product;

          _pagingController.notifyListeners();
        }
      },
    );
  }
}
