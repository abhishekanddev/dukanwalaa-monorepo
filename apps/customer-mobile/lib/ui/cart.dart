import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/cart.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/cart.dart';
import 'package:dukannwalaa/model/coupon.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class Cart extends GetView<CartController> {
  const Cart({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColor.whiteFB,
      appBar: appBar('Checkout'),
      body: SafeArea(
        child: GetBuilder<CartController>(builder: (controller) {
          return SizedBox(
            height: double.infinity,
            child: controller.isLoading
                ? loadingScreen()
                : Stack(
                    children: [
                      SingleChildScrollView(
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _items(),
                              _applyCouponSection(),
                              _billDetails(),
                              _payment(UserConstant.currentVendor),
                              SizedBox(
                                height: 25.h,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.only(top: 2.h),
                          color: MyColor.white,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              address(controller),
                              placeOrderButton(
                                hasAddress: (UserConstant
                                            .customer.addressList?.isNotEmpty ??
                                        false) &&
                                    (UserConstant.customer.addressList!.first
                                            .line1?.isNotEmpty ??
                                        false),
                                isVendorOpen:
                                    UserConstant.currentVendor.isStoreOpen ??
                                        false,
                                totalAmount: controller.totalAmount,
                                minimumOrderAmount: UserConstant
                                        .currentVendor.minOrderSizeAmount ??
                                    0,
                                displayName: controller.user?.displayName,
                                vendorClosureReason:
                                    UserConstant.currentVendor.reasonForClosure,
                                onAddAddress: () => controller.editAddress(),
                                onPlaceOrder: () =>
                                    controller.initiateOrderProcess(),
                              ),
                              SizedBox(height: 1.w)
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
          );
        }),
      ),
    );
  }

  Widget _payment(Vendor vendor) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 2.w, horizontal: 2.w),
      decoration: BoxDecoration(
          color: MyColor.white,
          borderRadius: BorderRadius.circular(2.h),
          border: Border.all(color: MyColor.grey7D, width: .5)),
      margin: EdgeInsets.symmetric(horizontal: 1.h, vertical: 2.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          boldDynamic('Payment Detail',
              textColor: MyColor.black, textSize: 17.sp),
          SizedBox(
            height: 1.w,
          ),
          Visibility(
            visible: vendor.paymentModes?.contains(StringConstant.cod) ?? false,
            child: Obx(
              () => InkWell(
                onTap: () {
                  controller.updateSelectedPaymentOption(StringConstant.cod);
                },
                child: Card(
                  color: MyColor.white,
                  child: Container(
                    padding: EdgeInsets.only(left: 2.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        mediumDynamic('Cash on Delivery',
                            textSize: 15.sp, textColor: MyColor.black1B),
                        Transform.scale(
                          scale: 1.3,
                          child: Checkbox(
                              activeColor: MyColor.green5A,
                              side: const BorderSide(
                                  color: MyColor.green5A, width: 1),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(3.w)),
                              value: controller.selectedPaymentOption.value ==
                                  StringConstant.cod,
                              onChanged: (value) {
                                controller.updateSelectedPaymentOption(
                                    StringConstant.cod);
                              }),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Visibility(
            visible:
                vendor.paymentModes?.contains(StringConstant.online) ?? false,
            child: Obx(
              () => InkWell(
                onTap: () {
                  controller.updateSelectedPaymentOption(StringConstant.online);
                },
                child: Card(
                  color: MyColor.white,
                  child: Container(
                    padding: EdgeInsets.only(left: 2.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        mediumDynamic('Online',
                            textSize: 15.sp, textColor: MyColor.grey5C),
                        Transform.scale(
                          scale: 1.3,
                          child: Checkbox(
                              activeColor: MyColor.green5A,
                              side: const BorderSide(
                                  color: MyColor.grey5C, width: 1),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(3.w)),
                              value: controller.selectedPaymentOption.value ==
                                  StringConstant.online,
                              onChanged: (value) {
                                controller.updateSelectedPaymentOption(
                                    StringConstant.online);
                              }),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 1.w,
          ),
          Visibility(
            //Only show when vendor has only cod payment options
            visible: vendor.paymentModes?.length == 1 &&
                vendor.paymentModes!.contains(StringConstant.cod),
            child: lightDynamic('Currently we are accepting only COD Orders',
                textSize: 13.sp),
          ),
        ],
      ),
    );
  }

  Widget _items() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 1.h, vertical: 2.w),
      padding: EdgeInsets.symmetric(vertical: 2.w),
      decoration: BoxDecoration(
          color: MyColor.white,
          borderRadius: BorderRadius.circular(2.h),
          border: Border.all(color: MyColor.grey7D, width: .5)),
      child: ListView.separated(
          separatorBuilder: (context, index) => const Divider(
                color: MyColor.whiteF2,
              ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) => cartRow(
              controller.cart[index],
              (qty, action) => controller
                  .upsertCartItem(qty, controller.cart[index], action: action)),
          itemCount: controller.cart.length),
    );
  }

  Widget _freeProductCartRow(Coupon coupon) {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: MyColor.green5A.withOpacity(0.05),
        borderRadius: BorderRadius.circular(2.w),

      ),
      child: Row(
        children: [
          loadNetworkImage(
            url: coupon.rewardProductImage ?? '',
            height: 10.w,
            width: 10.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                boldDynamic(coupon.rewardProductName ?? 'Free Item',
                    textSize: 14.sp, textColor: MyColor.green5A),
                SizedBox(height: .5.h),
                lightDynamic('Congratulations! You’ve unlocked a free item.',
                    textSize: 12.sp, textColor: MyColor.grey46),
              ],
            ),
          ),
          Icon(Icons.card_giftcard, color: MyColor.green5A, size: 6.w),
        ],
      ),
    );
  }

  Widget _billDetails() {
    return Obx(() {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: EdgeInsets.symmetric(horizontal: 1.h, vertical: 2.w),
        padding: EdgeInsets.symmetric(vertical: 2.w, horizontal: 2.w),
        decoration: BoxDecoration(
          color: MyColor.white,
          borderRadius: BorderRadius.circular(2.h),
          border: Border.all(color: MyColor.grey7D, width: .5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            boldDynamic('Bill Details',
                textColor: MyColor.black, textSize: 17.sp),
            SizedBox(height: 1.h),

            // Items Total Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    regularDynamic('Items total',
                        textColor: MyColor.black, textSize: 15.sp),
                    Container(
                      margin: EdgeInsets.only(left: 1.w),
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: .5.h),
                      decoration: BoxDecoration(
                        color: MyColor.blueFF,
                        borderRadius: BorderRadius.circular(1.w),
                      ),
                      child: regularDynamic(
                          'Saved ₹${controller.discountAmount}',
                          textSize: 12.sp,
                          textColor: MyColor.blueD5),
                    )
                  ],
                ),
                Row(
                  children: [
                    regularDynamic('₹${controller.totalCartMrp}',
                        textSize: 14.sp,
                        textColor: MyColor.grey46,
                        textDecoration: TextDecoration.lineThrough),
                    SizedBox(width: 1.w),
                    mediumDynamic('₹${controller.totalCartValue}',
                        textSize: 15.sp, textColor: MyColor.black),
                  ],
                ),
              ],
            ),

            SizedBox(height: 1.h),

            // Delivery Charges Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                regularDynamic('Delivery Charges',
                    textColor: MyColor.grey46, textSize: 15.sp),
                regularDynamic(
                  controller.deliveryAmount.isEqual(0)
                      ? 'Free'
                      : '₹${controller.deliveryAmount}',
                  textSize: 15.sp,
                  textColor: controller.deliveryAmount.isEqual(0)
                      ? MyColor.blueD5
                      : MyColor.grey46,
                ),
              ],
            ),

            SizedBox(height: 1.h),

            // Platform Fee Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                regularDynamic('Platform Fee',
                    textColor: MyColor.grey46, textSize: 15.sp),
                regularDynamic('₹${controller.platformFee}',
                    textSize: 15.sp, textColor: MyColor.grey46),
              ],
            ),

            // Coupon Discount Row — only when applied
            if (controller.couponApplied.value && controller.coupon != null) ...[
              SizedBox(height: 1.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  regularDynamic(
                    'Coupon (${controller.couponCode.value})',
                    textColor: Colors.green,
                    textSize: 15.sp,
                  ),
                  controller.coupon!.discountType == 'free_product'
                      ? regularDynamic(
                    'Free Product Added 🎁',
                    textSize: 15.sp,
                    textColor: Colors.green,
                  )
                      : regularDynamic(
                    '- ₹${controller.coupon!.discountAmount}',
                    textSize: 15.sp,
                    textColor: Colors.green,
                  ),
                ],
              ),
            ],


            const Divider(color: MyColor.whiteF2),

            // Grand Total Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                boldDynamic('Grand Total',
                    textColor: MyColor.black, textSize: 17.sp),
                boldDynamic(
                    '₹${controller.totalAmount - (controller.couponApplied.value ? controller.coupon!.discountAmount : 0)}',
                    textColor: MyColor.black,
                    textSize: 17.sp),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _applyCouponSection() {
    return Obx(() => Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 2.w, horizontal: 1.h),
          margin: EdgeInsets.symmetric(horizontal: 1.h, vertical: 2.h),
          decoration: BoxDecoration(
            color: MyColor.white,
            borderRadius: BorderRadius.circular(2.h),
            border: Border.all(color: MyColor.grey7D, width: 0.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: AnimatedCrossFade(
            duration: const Duration(milliseconds: 350),
            firstCurve: Curves.easeInOut,
            secondCurve: Curves.easeInOut,
            crossFadeState: controller.couponApplied.value
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: _couponInputSection(),
            secondChild: _couponAppliedCard(),
          ),
        ));
  }

  Widget _couponInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        boldDynamic('Have a Coupon?',
            textColor: MyColor.black, textSize: 17.sp),
        SizedBox(height: 1.2.h),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: controller.couponTextController,
                style:
                    regularTextStyle(fontSize: 15.sp, textColor: MyColor.black),
                decoration: InputDecoration(
                  hintText: 'Enter coupon code',
                  hintStyle: regularTextStyle(
                      textColor: MyColor.grey46, fontSize: 14.sp),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
                  filled: true,
                  fillColor: MyColor.whiteFB,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(2.h),
                    borderSide: const BorderSide(color: MyColor.grey7D),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(2.h),
                    borderSide:
                        const BorderSide(color: MyColor.green5A, width: 1.5),
                  ),
                ),
              ),
            ),
            SizedBox(width: 2.w),
            ElevatedButton(
              onPressed: controller.couponCode.value.isEmpty
                  ? null
                  : () {
                      controller.applyCoupon();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: MyColor.green3C,
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.6.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2.h),
                ),
                disabledBackgroundColor: MyColor.grey7D,
              ),
              child: semiBoldDynamic('Apply',
                  textColor: MyColor.white, textSize: 14.sp),
            ),
          ],
        ),
        SizedBox(height: 0.8.h),

        // Error Message
        Obx(() => AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: controller.couponError.value.isEmpty ? 0.0 : 1.0,
              child: controller.couponError.value.isEmpty
                  ? const SizedBox()
                  : Padding(
                      padding: EdgeInsets.only(left: 1.w, top: 0.5.h),
                      child: Text(
                        controller.couponError.value,
                        style: regularTextStyle(
                          textColor: MyColor.red40,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
            )),
      ],
    );
  }

  Widget _couponAppliedCard() {
    return Obx(() {
      if (!controller.couponApplied.value) return const SizedBox();

      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: MyColor.greenED,
          borderRadius: BorderRadius.circular(2.h),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Coupon applied header row
            Row(
              children: [
                loadLottieAsset(
                  'lt_order_complete',
                  width: 30,
                  height: 30,
                  repeat: true,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: mediumDynamic(
                    'Coupon "${controller.couponCode.value}" Applied Successfully!',
                    textColor: MyColor.green5A,
                    textSize: 15.sp,
                  ),
                ),
                InkWell(
                  onTap: () {
                    controller.removeCoupon();
                  },
                  child: Icon(Icons.close, color: MyColor.red40, size: 20.sp),
                ),
              ],
            ),

            SizedBox(height: 2.h),

            // Free product list if exists
            if (controller.freeProducts.isNotEmpty) ...{
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _freeProductCartRow(controller.coupon!),
                ],
              )
            } else
              Container(
                padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 2.w),
                decoration: BoxDecoration(
                  color: MyColor.greenLight.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(1.5.h),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left side — Coupon name
                    regularDynamic(
                      'Coupon (${controller.couponCode.value})',
                      textColor: Colors.green,
                      textSize: 15.sp,
                    ),

                    // Right side — Amount or Free Product
                    regularDynamic(
                      '- ₹${controller.coupon!.discountAmount}',
                      textSize: 15.sp,
                      textColor: Colors.green,
                    ),
                  ],
                ),
              )
          ],
        ),
      );
    });
  }


}
