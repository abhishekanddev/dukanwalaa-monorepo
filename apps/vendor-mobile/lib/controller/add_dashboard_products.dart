import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:vendor/model/dashboard_items.dart';
import 'package:vendor/model/paging_response.dart';
import 'package:vendor/model/product.dart';
import 'package:vendor/services/product.dart';
import 'package:vendor/utils/utility.dart';

class AddDashboardProductController extends GetxController {
  var isLoading = false.obs;
  TextEditingController titleText = TextEditingController();
  TextEditingController searchText = TextEditingController();

  Rx<DashboardProduct> selectedDashboardProduct = DashboardProduct().obs;
  bool isEdit = false;

  static const _pageSize = 10; // Number of items per page
  final PagingController<int, Product> _pagingController =
      PagingController(firstPageKey: 0);

  // Expose the paging controller as a public property
  PagingController<int, Product> get pagingController => _pagingController;

  @override
  void onInit() async {
    super.onInit();
    _pagingController.addPageRequestListener((pageKey) {
      if (pageKey == 0) return;
      _fetchPage(pageKey);
    });

    if (Get.arguments != null) {
      isEdit = true;
      selectedDashboardProduct.value = Get.arguments;
      titleText.text = selectedDashboardProduct.value.title??'';
    }
  }

  onSearch() async {
    isLoading.value = true;
    _pagingController.itemList = null;
    _pagingController.notifyPageRequestListeners(1);
    isLoading.value = false;
    hideKeyboard();
  }

  // Method to fetch the next page of products
  Future<void> _fetchPage(int pageKey) async {
    try {
      final PagingProductData response = await ProductService.searchProducts(
          searchText: searchText.text, page: pageKey, pageSize: _pageSize);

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

  Future<void> createDashboardItem() async {
    isLoading.value = true;
    var res = false;

    if (isEdit) {
      res = await ProductService.editDashboard(
          selectedDashboardProduct.value, selectedDashboardProduct.value.id);
    } else {
      res =
          await ProductService.createDashboard(selectedDashboardProduct.value);
    }
    if (res) {
      Get.back(result: true);
    }
    isLoading.value = false;
    return;
  }
}
