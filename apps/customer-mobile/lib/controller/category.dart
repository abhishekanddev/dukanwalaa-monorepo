import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/model/paging_response.dart'; // Importing the PagingResponse model
import 'package:dukannwalaa/model/product.dart';
import 'package:dukannwalaa/repository/cart_repository.dart';
import 'package:dukannwalaa/services/cart.dart';
import 'package:dukannwalaa/services/product.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart'; // Importing the pagination library

class CategoryController extends GetxController {
  CartRepository cartRepository = CartRepository();
  String pageTitle = 'Categories';
  String pageType = StringConstant.searchProduct;
  var isLoading = false;
  String categoryIds = "";

  // Pagination controller
  static const _pageSize = 10; // Number of items per page
  final PagingController<int, Product> _pagingController =
      PagingController(firstPageKey: 1);

  // Expose the paging controller as a public property
  PagingController<int, Product> get pagingController => _pagingController;

  @override
  void onInit() async {
    super.onInit();
    CartService.updateCartCard();
    if (Get.arguments == null) return;
    pageTitle = Get.arguments.containsKey('title')
        ? Get.arguments['title']
        : 'Products';
    categoryIds = Get.arguments.containsKey('id') ? Get.arguments['id'] : '';

    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });
  }

  // Method to fetch the next page of products
  Future<void> _fetchPage(int pageKey) async {
    try {
      final PagingData response = await ProductService.searchProducts(
          page: pageKey, categoryIds: categoryIds, pageSize: _pageSize);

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
    update();
  }
}
