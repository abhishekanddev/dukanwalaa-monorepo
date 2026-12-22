import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:vendor/common/widgets/add_product.dart';
import 'package:vendor/model/categories.dart';
import 'package:vendor/model/paging_response.dart';
import 'package:vendor/model/product.dart';
import 'package:vendor/routes/routes.dart';
import 'package:vendor/services/product.dart';
import 'package:vendor/utils/alert_box.dart';
import 'package:vendor/utils/cache_manager.dart';

class SearchProductController extends GetxController {
  final FocusNode searchFocusNode = FocusNode();
  String pageTitle = 'Search Product';

  var searchTextController = TextEditingController();
  RxBool isDataVisible = false.obs;

  // Pagination controller
  static const _pageSize = 10; // Number of items per page
  final PagingController<int, Product> _pagingController =
      PagingController(firstPageKey: 0);

  // Expose the paging controller as a public property
  PagingController<int, Product> get pagingController => _pagingController;

  @override
  void onInit() async {
    super.onInit();

    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });
  }

  // Method to fetch the next page of products
  Future<void> _fetchPage(int pageKey) async {
    try {
      final PagingProductData response = await ProductService.searchProducts(
          searchText: searchTextController.text,
          page: pageKey,
          pageSize: _pageSize);

      final hasNextPage =
          response.metadata.hasNextPage; // Check if there are more items
      if (response.data.isEmpty) {
        _pagingController.appendLastPage([]);
      } else {
        final nextPageKey = hasNextPage ? pageKey + 1 : null;
        _pagingController.appendPage(response.data, nextPageKey);
      }
    } catch (error) {
      _pagingController.error = error;
    }
  }

  onSearch() async {
    isDataVisible.value = false;
    _pagingController.itemList = null;
    _pagingController.notifyPageRequestListeners(1);
    isDataVisible.value = true;
  }

  Future<void> toggleProductStatus(Product product, bool status) async {
    // Update the state of the product
    product.isActive = status;

    var res = await ProductService.updateProductAvailability(
        product.id ?? '', status);
    if (res) {
      final updatedItems = List<Product>.from(_pagingController.itemList ?? []);
      final index = updatedItems.indexWhere((item) => item.id == product.id);
      if (index != -1) {
        updatedItems[index] = product;
        _pagingController.itemList = updatedItems;
      }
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

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }
}
