import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/model/paging_response.dart';
import 'package:dukannwalaa/model/product.dart';
import 'package:dukannwalaa/repository/cart_repository.dart';
import 'package:dukannwalaa/services/cart.dart';
import 'package:dukannwalaa/services/product.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class SearchProductController extends GetxController {
  final FocusNode searchFocusNode = FocusNode();
  CartRepository cartRepository = CartRepository();
  String pageTitle = 'Search Product';

  var searchTextController = TextEditingController().obs;
  String lastSearchQuery = '';

  RxBool isLoading = false.obs;

  // Pagination controller
  static const _pageSize = 10; // Number of items per page
  final PagingController<int, Product> _pagingController =
      PagingController(firstPageKey: 0);

  // Expose the paging controller as a public property
  PagingController<int, Product> get pagingController => _pagingController;

  @override
  void onInit() async {
    super.onInit();
    CartService.updateCartCard();
    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });

    var arg = Get.arguments;
    if (arg != null && arg['query'] != null) {
      searchTextController.value.text = arg['query'];
      onSearch();
    }
  }

  // Method to fetch the next page of products
  Future<void> _fetchPage(int pageKey) async {
    try {
      isLoading.value = true;
      final PagingData response = await ProductService.searchProducts(
          searchText: searchTextController.value.text,
          page: pageKey,
          pageSize: _pageSize);

      final hasNextPage =
          response.metadata.hasNextPage; // Check if there are more items
      if (response.data.isEmpty) {
        if (pageKey == 1) _pagingController.itemList = null;
        _pagingController.appendLastPage([]);
      } else {
        if (pageKey == 1) _pagingController.itemList = null;
        final nextPageKey = hasNextPage ? pageKey + 1 : null;
        _pagingController.appendPage(response.data, nextPageKey);
      }
    } catch (error) {
      _pagingController.error = error;
    } finally {
      isLoading.value = false;
      // isLoading.refresh();
    }
  }

  onSearch() async {
    _pagingController.notifyPageRequestListeners(1);
    hideKeyboard();
    searchTextController.refresh();
  }

  upsertCartItem(int qty, Product product,
      {String action = StringConstant.cartUpdate}) async {
    Cart cart = Cart(
        id: product.id,
        vendorId: UserConstant.currentVendor.id,
        cartItem: product,
        quantity: qty,
        gst: product.taxRate,
        price: double.parse(product.price ?? '0'),
        discountPrice: double.parse(product.discountPrice ?? '0'));
    if (action == StringConstant.cartInsert) {
      await cartRepository.insertCartItem(cart);
    } else if (action == StringConstant.cartUpdate) {
      await cartRepository.updateCartItem(cart);
    } else if (action == StringConstant.cartDelete) {
      await cartRepository.deleteCartItem(cart);
    }
    CartService.updateCartCard();
    _pagingController.notifyListeners();
    update();
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }
}
