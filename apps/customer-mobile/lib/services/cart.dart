import 'package:dukannwalaa/common/constant/cart.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/dashboard.dart';
import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/model/coupon.dart';
import 'package:dukannwalaa/model/order.dart';
import 'package:dukannwalaa/repository/cart_repository.dart';
import 'package:dukannwalaa/services/api_service.dart';
import 'package:dukannwalaa/services/product.dart';
import 'package:dukannwalaa/utility/controller.dart';
import 'package:dukannwalaa/utility/type_converter.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CartService {
  static updateCartCard() async {
    CartRepository cartRepository = CartRepository();
    CartConstant.cartItems.value = await cartRepository.getCart() ?? [];
    CartConstant.totalCartProducts.value =
        await cartRepository.getTotalCartProducts() ?? 0;
    if (CartConstant.totalCartProducts.value != 0) {
      double deliveryAmount = 0.0;
      double totalCartValue = 0.0;
      totalCartValue = await cartRepository.getTotalCartValue() ?? 0.0;
      if (totalCartValue.isGreaterThan(CartConstant.freeDeliveryOrderAmount)) {
        deliveryAmount = 0.0;
      } else {
        deliveryAmount = 40.0;
        CartConstant.totalAmount.value = totalCartValue + deliveryAmount;
        CartConstant.totalCartAmount.value = totalCartValue;
      }
      double totalCartMrp = await cartRepository.getTotalCartMrp() ?? 0.0;
      var discountAmount = totalCartMrp - totalCartValue;
      CartConstant.totalAmount.value =
          totalCartMrp - discountAmount + deliveryAmount;
      CartConstant.totalCartAmount.value = totalCartMrp - discountAmount;
    }
  }

  static getDeliveryChargeForOrderInvoice(Order orders) {}

  Future<bool> isProductAddedInCart(pid) async {
    CartRepository cartRepository = CartRepository();
    try {
      var res = await cartRepository.getCartById(pid);
      return res == null ? false : true;
    } catch (e) {
      return false;
    }
  }

  Future<Cart?> getCartItemByProductBy(pid) async {
    CartRepository cartRepository = CartRepository();
    try {
      return await cartRepository.getCartById(pid);
    } catch (e) {
      return null;
    }
  }

  static DateTime parseTime(String timeString) {
    final format = DateFormat('hh:mm a');
    final parsedTime = format.parse(timeString);

    // Get the current date
    final now = DateTime.now();

    // Combine the parsed time with the current date
    final combinedDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      parsedTime.hour,
      parsedTime.minute,
      parsedTime.second,
      parsedTime.millisecond,
      parsedTime.microsecond,
    );

    return combinedDateTime;
  }

  static Future<List<Cart>?> syncLocalCart() async {
    CartRepository cartRepository = CartRepository();
    List<Cart>? localCart = await cartRepository.getCart();

    if (localCart == null || localCart.isEmpty) return localCart;

    DashboardController controller = getDashboardController(); // ✅ Fetch once
    List<String> outOfStockProducts =
        []; // ✅ Collect notifications to avoid spam

    for (int i = localCart.length - 1; i >= 0; i--) {
      var item = localCart[i];
      var latestProduct =
          await ProductService.getProductFromId(pid: item.cartItem?.id ?? '');

      if (latestProduct.stock == 0) {
        await cartRepository.deleteCartItem(item);
        localCart.removeAt(i);
        outOfStockProducts
            .add(latestProduct.name ?? ''); // ✅ Collect notification message
      } else {
        item.price = toDouble(latestProduct.price);
        item.discountPrice = toDouble(latestProduct.discountPrice);
        item.cartItem = latestProduct;
        await cartRepository.updateCartItem(item);
      }
    }

    // ✅ Update local storage and UI once (avoiding multiple unnecessary updates)
    CartConstant.cartItems.value = localCart;
    controller.update(); // ✅ Update dashboard once

    // ✅ Show a single notification for all out-of-stock products
    if (outOfStockProducts.isNotEmpty) {
      showSnackBar('${outOfStockProducts.join(', ')} are out of stock');
    }

    return localCart;
  }

  static Future<Coupon?> applyCoupon(
      String code, double cartTotal, RxString msg) async {
    Coupon? coupon;
    try {
      var res = await ApiService.instance
          .postRequest(endpoint: 'coupon/apply', data: {
        "coupon_code": code,
        "cart_total": cartTotal,
      });
      coupon = Coupon.fromJson(res['data']);
      return coupon;
    } catch (e) {
      msg.value = e.toString();
      return coupon;
    }
  }
}
