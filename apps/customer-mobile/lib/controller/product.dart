import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/model/product.dart';
import 'package:dukannwalaa/repository/cart_repository.dart';
import 'package:dukannwalaa/services/cart.dart';
import 'package:dukannwalaa/services/product.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/type_converter.dart';
import 'package:get/get.dart';

class ProductController extends GetxController {
  var productId = '';
  var cartQty = 0;
  var isAddedInCart = false;
  var cartRepository = CartRepository();

  var isLoading = true.obs;

  Product? product;

  @override
  Future<void> onInit() async {
    super.onInit();

    var argument = Get.arguments;
    if (argument != null && argument['id'] != null) {
      productId = argument['id'];
      await getProductCartDetail();
      await getProductDetail(productId.toString());
    } else {
      showSnackBar('Something went please try again later');
      Get.back();
    }
  }

  getProductCartDetail() async{
    Cart? cart = await CartService().getCartItemByProductBy(productId);
    if (cart != null) {
      isAddedInCart = true;
      cartQty = cart.quantity ?? 0;
    }else{
      isAddedInCart = false;
    }
    update();
  }

  updateCartUI() async {
    isAddedInCart = await CartService().isProductAddedInCart(productId);
  }

  getProductDetail(String productId) async {
    isLoading.value = true;
    update();
    try {
      product = await ProductService.getProductFromId(pid: productId);
    } on Exception catch (e) {
      showSnackBar(e.toString());
    }
    isLoading.value = false;
    update();
  }

  upsertCartItem(int qty, Product product,
      {String action = StringConstant.cartUpdate}) async {
    if (product.price == null || toDouble(product.price).isEqual(0)) {
      showSnackBar('Something went wrong');
      return;
    }
    Cart cart = Cart(
        vendorId: UserConstant.currentVendor.id,
        id: product.id,
        cartItem: product,
        quantity: qty,
        gst: product.taxRate,
        price: double.parse(product.price!),
        discountPrice: double.parse(product.discountPrice ?? '0'));
    if (action == StringConstant.cartInsert) {
      isAddedInCart = true;
      await cartRepository.insertCartItem(cart);
    } else if (action == StringConstant.cartUpdate) {
      await cartRepository.updateCartItem(cart);
      isAddedInCart = true;
    } else if (action == StringConstant.cartDelete) {
      await cartRepository.deleteCartItem(cart);
      isAddedInCart = false;
    }
    cartQty = qty;
    CartService.updateCartCard();
    update();
  }
}
