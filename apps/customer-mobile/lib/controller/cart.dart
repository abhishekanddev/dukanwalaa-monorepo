import 'package:dukannwalaa/common/constant/cart.dart';
import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/model/coupon.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/model/order.dart';
import 'package:dukannwalaa/model/product.dart';
import 'package:dukannwalaa/repository/cart_repository.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/cart.dart';
import 'package:dukannwalaa/services/order.dart';
import 'package:dukannwalaa/services/payment.dart';
import 'package:dukannwalaa/utility/alert_box.dart';
import 'package:dukannwalaa/utility/controller.dart';
import 'package:dukannwalaa/utility/payment.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/type_converter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class CartController extends GetxController {
  var cartRepository = CartRepository();

  RxString selectedPaymentOption = ''.obs;

  var isLoading = false;

  List<Cart> cart = [];
  var totalCartMrp = 0.0;
  var totalCartValue = 0.0;
  var totalAmount = 0.0;
  var deliveryAmount = 0.0;
  num platformFee = CartConstant.platformFee;
  var discountAmount = 0.0;

  late String userId;

  getAllCart() async {
    cart = await CartService.syncLocalCart() ?? [];
    isLoading = false;
  }

  Customer? user;

//Coupon
  var couponTextController = TextEditingController();
  var couponCode = ''.obs;
  var couponApplied = false.obs;
  var couponError = ''.obs;
  Coupon? coupon;
  RxList<Product> freeProducts = <Product>[].obs;

  @override
  void onInit() async {
    super.onInit();
    isLoading = true;
    update();
    await getAllCart();
    await getUserDetail();
    // Removed redundant loading state setting
    await calculatePriceDetail(); // Wait for price calculation to complete
    defaultPaymentOption();
    isLoading = false; // Set loading state to false

    couponTextController.addListener(() {
      couponCode.value = couponTextController.text.trim();
      if (couponError.value.isNotEmpty) {
        couponError.value = '';
      }
    });
    update();
  }

  getUserDetail() async {
    userId = UserConstant.customer.id ?? '';
    user = UserConstant.customer;
    update();
  }

  calculateDeliveryAmount() {
    if (totalCartValue.isGreaterThan(CartConstant.freeDeliveryOrderAmount)) {
      deliveryAmount = 0.0;
    } else {
      deliveryAmount = 20.0;
    }
  }

  calculateTotalAmount() {
    totalAmount = totalCartValue + deliveryAmount + platformFee;
  }

  calculateDiscountAmount() {
    discountAmount = totalCartMrp - totalCartValue;
    totalAmount = totalCartMrp - discountAmount + deliveryAmount + platformFee;
  }

  calculatePriceDetail() async {
    try {
      totalCartValue = await cartRepository.getTotalCartValue() ?? 0.0;
      calculateDeliveryAmount();
      totalCartMrp = await cartRepository.getTotalCartMrp() ?? 0.0;
      calculateDiscountAmount();
      await getAllCart();
      update();
    } catch (e) {
      showSnackBar('Error calculating price details: ${e.toString()}');
    }
  }

  upsertCartItem(int qty, Cart cart,
      {String action = StringConstant.cartUpdate}) async {
    try {
      cart.quantity = qty;
      if (action == StringConstant.cartInsert) {
        await cartRepository.insertCartItem(cart);
      } else if (action == StringConstant.cartUpdate) {
        await cartRepository.updateCartItem(cart);
      } else if (action == StringConstant.cartDelete) {
        await cartRepository.deleteCartItem(cart);
        //If All Cart Items Deleted
        if (this.cart.length == 1) {
          Get.back();
          return;
        }
      }

      await calculatePriceDetail();
      checkCouponValidityAfterCartChange();
      update();
    } catch (e) {
      showSnackBar('Error updating cart item: ${e.toString()}');
    }
  }

  initiateOrderProcess() async {
    if (user?.addressList?.isEmpty == true) {
      showSnackBar('Please add address first', actionName: 'address',
          actionCallBack: () {
        editAddress();
      });
      return;
    } else if (user?.addressList?.first.line1?.isEmpty == true) {
      showSnackBar('Please add complete address', actionName: 'address',
          actionCallBack: () {
        editAddress();
      });
    } else if (cart.isEmpty) {
      showSnackBar('No product found in cart, ');
      return;
    }

    alertBoxConfirmation(
        title: 'Order Confirmation',
        yes: () async {
          isLoading = true;
          update();

          Order order = prepareOrder();
          try {
            if (selectedPaymentOption.value == StringConstant.cod) {
              await placeOrder(order);
            } else {
              onlinePayment(order);
            }
          } catch (e) {
            showSnackBar('Error placing order: ${e.toString()}');
          }
        });
  }

  Order prepareOrder() {
    List<Products> products = cart.map((e) => getProductsFromCart(e)).toList();

    double latitude = user?.addressList?.first.latitude ?? 0.0;
    double longitude = user?.addressList?.first.longitude ?? 0.0;
    return Order(
        customerId: userId,
        products: products,
        totalAmount: totalAmount,
        discount: discountAmount,
        deliveryCharge: deliveryAmount,
        cod: true,
        orderStatus: StringConstant.orderAwaitingConfirmation,
        subTotal: totalCartMrp,
        address: addressIntoString(user),
        name: user?.displayName,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
        vendorId: UserConstant.currentVendor.id,
        mobile: user?.mobile.toString(),
        platformFee: platformFee.toInt(),
        paymentMode: selectedPaymentOption.value,
        coupon: coupon,
        latitude: latitude,
        longitude: longitude);
  }

  placeOrder(Order order) async {
    if (cart.isEmpty) return;
    Order result = await OrderService.placeOrder(order);
    if (result.id?.isNotEmpty == true) {
      cart.clear();
      cartRepository.deleteCartForCurrentVendor();
      Get.toNamed(Routes.orderSuccess, arguments: {
        'order': result,
      });
      getDashboardController().update();
      update();
    }
  }

  onlinePayment(Order order) async {
    PaymentService.initiatePayment(
        order: order,
        onFailure: (PaymentFailureResponse response) {
          PaymentUtils.handleRazorPayFailure(response);
          isLoading = false;
          update();
        },
        onSuccess: (PaymentSuccessResponse response) async {
          //Verify payment with backend
          bool res = await PaymentService.verifyPayment(response);
          if (res) {
            order.razorPayOrderId = response.orderId;
            placeOrder(order);
          } else {
            alertBox(title: 'Error', middleText: 'Something went wrong');
          }
        });
  }

  // Method to update the selected payment option
  void updateSelectedPaymentOption(String option) {
    selectedPaymentOption.value = option;
  }

  defaultPaymentOption() {
    if (UserConstant.currentVendor.paymentModes?.contains(StringConstant.cod) ??
        false) {
      selectedPaymentOption.value = StringConstant.cod;
    } else {
      selectedPaymentOption.value = StringConstant.online;
    }
  }

  editAddress() {
    Get.toNamed(Routes.editAccount, arguments: user?.addressList?.first)
        ?.then((value) => {
              if (value != null && value is Address)
                {
                  user?.addressList?.clear(),
                  user?.addressList?.add(value),
                },
              getUserDetail(),
              update()
            });
  }

  Future<void> applyCoupon() async {
    couponApplied.value = false;
    couponError.value = '';

    coupon = await CartService.applyCoupon(
        couponCode.value, totalAmount, couponError);

    if (coupon != null) {
      switch (coupon!.discountType) {
        case 'free_product':
          if (coupon != null &&
              coupon?.rewardProductId != null &&
              coupon!.rewardProductImage != null) {
            freeProducts.add(Product(
                id: coupon!.rewardProductId,
                mainImageUrl: coupon!.rewardProductImage ?? "",
                name: coupon!.rewardProductName ?? ''));
            showSnackBar(
                '🎁 ${coupon!.rewardProductName} added to your cart for free!');
          } else {
            showSnackBar('⚠️ Something wrong with this Coupon.');
            return;
          }
          break;

        case 'fixed':
        case 'percentage':
          await recalculateCouponDiscount();
          break;

        default:
          showSnackBar('Coupon applied!');
      }

      couponApplied.value = true;
      update();
    }
  }

  void checkCouponValidityAfterCartChange() {
    if (couponApplied.value && coupon != null) {
      if (totalAmount < (coupon?.minCartValue ?? 0)) {
        couponApplied.value = false;
        coupon = null;
        couponCode.value = '';
        couponTextController.clear();
        freeProducts.clear();
        showSnackBar(
          '⚠️ Coupon removed — minimum cart value not met anymore.',
          backgroundColor: MyColor.red,
        );
      } else {
        recalculateCouponDiscount();
      }
    }
  }

  Future<void> addFreeProductToFreeProductList(Product product) async {
    freeProducts.add(product);
    update();
  }

// Utility snackBar method
  void showSnackBar1(String message, {Color backgroundColor = Colors.black}) {
    Get.snackbar(
      'Notification',
      message,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> recalculateCouponDiscount() async {
    if (coupon != null) {
      double discount = 0;

      switch (coupon!.discountType) {
        case 'fixed':
          discount = coupon!.discountValue as double;
          break;

        case 'percentage':
          discount = (totalAmount * (coupon!.discountValue) / 100);
          if (coupon!.maxDiscount < discount) discount = coupon!.maxDiscount;
          coupon?.discountAmount = discount;
          break;

        default:
          // no-op for free_product or unknown
          break;
      }

      update();
    }
  }

  void removeCoupon() {
    couponTextController.clear();
    couponCode.value = '';
    couponApplied.value = false;
    coupon = null;
    freeProducts.clear(); // Clear free products list
    calculateTotalAmount(); // Recalculate total without coupon
    update();
  }
}
