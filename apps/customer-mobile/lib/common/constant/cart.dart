import 'package:dukannwalaa/model/cart.dart';
import 'package:get/get.dart';

class CartConstant {
  static RxInt totalCartProducts = 0.obs;
  static RxDouble totalAmount = 0.0.obs;
  static RxDouble totalCartAmount = 0.0.obs;
  static num minimumOrderAmount = 0.0;
  static RxList<Cart> cartItems = <Cart>[].obs;

  static num deliveryAmount = 0.0;
  static num freeDeliveryOrderAmount = 0.0;
  static num platformFee = 0.0;
}
