import 'package:dukannwalaa/common/constant/cart.dart';
import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/product.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/cart.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/date.dart';
import 'package:dukannwalaa/utility/type_converter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

Widget cartRow(Cart? cart, Function(int qty, String action) updateProduct) {
  return Container(
    margin: EdgeInsets.only(left: 2.w),
    padding: EdgeInsets.all(2.w),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          onTap: () => Get.toNamed(Routes.product,
              arguments: {'id': cart?.cartItem?.id}),
          child: loadNetworkImage(
              height: 15.w,
              width: 15.w,
              url: cart?.cartItem?.mainImageUrl ?? '',
              boxFit: BoxFit.scaleDown),
        ),
        SizedBox(
          width: 2.w,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              mediumDynamic(cart?.cartItem?.name,
                  textColor: MyColor.black,
                  maxLines: 2,
                  textSize: 14.sp,
                  textAlign: TextAlign.start),
              regularDynamic('${cart?.cartItem?.unit}',
                  textColor: MyColor.black3D, textSize: 14.sp),
            ],
          ),
        ),
        SizedBox(
          width: 1.w,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            productAddRemoveCard(true, updateProduct, cart?.quantity ?? 0),
            SizedBox(
              height: 1.w,
            ),
            Row(
              children: [
                mediumDynamic('₹${cart?.cartItem?.price}',
                    textColor: MyColor.greyAC,
                    textSize: 14.sp,
                    decoration: TextDecoration.lineThrough),
                SizedBox(width: .5.w),
                mediumDynamic('₹${cart?.cartItem?.discountPrice}',
                    textSize: 15.sp, textColor: MyColor.black),
              ],
            ),
          ],
        )
      ],
    ),
  );
}

Widget cartCard({Function? onResume}) {
  RxInt totalCartProducts = CartConstant.totalCartProducts;
  RxList<Cart> cartItems = CartConstant.cartItems;

  return Obx(() => Visibility(
      visible: totalCartProducts.value.isGreaterThan(0),
      child: Align(
          alignment: Alignment.bottomCenter,
          child: InkWell(
            onTap: () => Get.toNamed(
              Routes.cart,
              preventDuplicates: true,
            )?.then((value) => {
                  if (onResume != null) onResume(),
                  CartService.updateCartCard(),
                }),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.w),
              margin: EdgeInsets.only(bottom: 10.w),
              height: 7.h,
              decoration: BoxDecoration(
                  color: MyColor.green00,
                  borderRadius: BorderRadius.circular(7.h)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Image List (Now using Stack and Positioned)
                  Flexible(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        double itemWidth = 6.h; // Width of each item
                        double overlap = 3.h; // Overlap amount
                        int maxItems = 4; // Maximum number of items to display
                        int itemCount = cartItems.length;
                        if (itemCount > maxItems) {
                          itemCount = maxItems;
                        }
                        double totalWidth =
                            itemWidth + (itemCount - 1) * (itemWidth - overlap);

                        return SizedBox(
                          height: itemWidth,
                          width: totalWidth,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: List.generate(itemCount, (index) {
                              return Positioned(
                                left: index * (itemWidth - overlap),
                                child: Container(
                                  width: itemWidth,
                                  height: itemWidth,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6.h),
                                    color: MyColor.white,
                                    border: Border.all(
                                        color: MyColor.yellow1C, width: 3),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(3.h),
                                    child: loadNetworkImage(
                                      width: itemWidth,
                                      height: itemWidth,
                                      url: cartItems.reversed
                                          .toList()[index]
                                          .cartItem!
                                          .mainImageUrl!,
                                      boxFit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      },
                    ),
                  ),
                  const VerticalDivider(),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      mediumDynamic('View Cart',
                          textSize: 15.sp, textColor: MyColor.white),
                      regularDynamic('${cartItems.length} Items',
                          textSize: 14.sp, textColor: MyColor.white),
                    ],
                  ),
                ],
              ),
            ),
          ))));
}

Widget placeOrderButton({
  required bool hasAddress,
  required bool isVendorOpen,
  required num totalAmount,
  required num minimumOrderAmount,
  required String? displayName,
  required VoidCallback onAddAddress,
  required VoidCallback onPlaceOrder,
  String? vendorClosureReason,
  bool isLoading = false,
}) {
  DateTime now = DateTime.now();
  String currentDay = getDayName(now.weekday);

  Widget content;

  // Vendor is offline.
  if (!isVendorOpen) {
    content = _buildDisabledButton(
      vendorClosureReason ??
          '${UserConstant.currentVendor.businessName} is currently not accepting orders. Please try again later!',
    );
  }
  // Shop is closed today per vendor's closedDays.
  else if (UserConstant.currentVendor.closedDays?.contains(currentDay) ==
      true) {
    content = _buildDisabledButton(
      'Today, ${UserConstant.currentVendor.businessName} is closed.',
    );
  } else {
    // Get today's operating timings.
    OrderAcceptanceTiming? todayTiming = getTimingForDay(currentDay);
    DateTime? startTime, endTime;
    if (todayTiming != null) {
      startTime =
          adjustTimeToDate(CartService.parseTime(todayTiming.startTime), now);
      endTime =
          adjustTimeToDate(CartService.parseTime(todayTiming.endTime), now);
    }

    // Shop hasn't opened yet today.
    if (startTime != null && now.isBefore(startTime)) {
      String openingTimeStr = DateFormat.jm().format(startTime);
      content = _buildDisabledButton(
        '${UserConstant.currentVendor.businessName} will open today at $openingTimeStr.',
        messageColor: MyColor.orange02,
      );
    }
    // Shop closed for today: calculate tomorrow's timing.
    else if (startTime != null && endTime != null && now.isAfter(endTime)) {
      // Calculate tomorrow's date and day.
      DateTime tomorrowDate =
          DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
      String tomorrowDay = getDayName(tomorrowDate.weekday);

      OrderAcceptanceTiming? tomorrowTiming = getTimingForDay(tomorrowDay);

      if (tomorrowTiming != null) {
        DateTime tomorrowStartTime = adjustTimeToDate(
            CartService.parseTime(tomorrowTiming.startTime), tomorrowDate);
        String openingTimeStr = DateFormat.jm().format(tomorrowStartTime);
        content = _buildDisabledButton(
          '${UserConstant.currentVendor.businessName} will open tomorrow at $openingTimeStr.',
          messageColor: MyColor.orange02,
        );
      } else {
        // Fallback if no timing is available for tomorrow.
        content = _buildDisabledButton(
          '${UserConstant.currentVendor.businessName} will open tomorrow.',
          messageColor: MyColor.orange02,
        );
      }
    }
    // Shop is open now.
    else if (startTime != null &&
        endTime != null &&
        now.isAfter(startTime) &&
        now.isBefore(endTime)) {
      content = Column(
        key: const ValueKey('order_button'),
        children: [
          InkWell(
            onTap: () {
              if (!hasAddress) {
                onAddAddress();
              } else if (totalAmount >= minimumOrderAmount) {
                onPlaceOrder();
              }
            },
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
              width: double.infinity,
              height: 6.h,
              decoration: BoxDecoration(
                color: getPlaceOrderButtonColor(
                    hasAddress, isVendorOpen, totalAmount, minimumOrderAmount),
                borderRadius: BorderRadius.circular(2.w),
              ),
              child: Center(
                child: isLoading
                    ? const CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(MyColor.white),
                      )
                    : mediumDynamic(
                        !hasAddress
                            ? UserConstant.customer.addressList!.first.line1
                                        ?.isEmpty ==
                                    true
                                ? 'Complete Address'
                                : 'Add Address'
                            : 'Place Order',
                        textColor: MyColor.white,
                        textSize: 17.sp,
                      ),
              ),
            ),
          ),
          // Display minimum order amount message.
          Visibility(
            visible: totalAmount < minimumOrderAmount,
            child: Container(
              margin: EdgeInsets.only(bottom: 1.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  regularDynamic(
                    'Minimum order amount is ',
                    textSize: 13.sp,
                    textColor: MyColor.grey61,
                  ),
                  mediumDynamic(
                    '₹$minimumOrderAmount.',
                    textSize: 14.sp,
                    textColor: MyColor.black1B,
                  ),
                ],
              ),
            ),
          ),
          // Warn if shop is closing soon (within 30 minutes).
          Visibility(
            visible:
                now.isAfter(endTime.subtract(const Duration(minutes: 30))) &&
                    now.isBefore(endTime),
            child: Container(
              margin: EdgeInsets.only(bottom: 1.w),
              child: regularDynamic(
                'Shop is closing soon at ${DateFormat.jm().format(endTime)}. Please place your order quickly!',
                textSize: 13.sp,
                textColor: MyColor.grey61,
              ),
            ),
          ),
        ],
      );
    }
    // Fallback default message.
    else {
      content = _buildDisabledButton(
        '${UserConstant.currentVendor.businessName} is currently not accepting orders. Please try again later!',
      );
    }
  }

  // AnimatedSwitcher provides smooth transitions between states.
  return AnimatedSwitcher(
    duration: const Duration(milliseconds: 300),
    transitionBuilder: (Widget child, Animation<double> animation) =>
        FadeTransition(opacity: animation, child: child),
    child: content,
  );
}

Widget _buildDisabledButton(String message, {Color? messageColor}) {
  return Container(
    key: ValueKey('${message}_${DateTime.now().millisecondsSinceEpoch}'),
    padding: EdgeInsets.symmetric(vertical: 4.w, horizontal: 2.w),
    margin: EdgeInsets.all(3.w),
    decoration: BoxDecoration(
      color: MyColor.greyE0,
      borderRadius: BorderRadius.circular(8.0),
    ),
    child: Center(
      child: semiBoldDynamic(
        message,
        textColor: messageColor ?? MyColor.red69,
        textSize: 16.sp,
        textAlign: TextAlign.center,
      ),
    ),
  );
}

Widget address(controller) {
  return Visibility(
    visible: controller.user?.displayName != null,
    child: Flexible(
      child: Row(
        children: [
          SizedBox(width: 2.w),
          const Icon(Icons.home),
          SizedBox(width: 2.w),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                regularDynamic(
                    textSize: 15.sp,
                    'Delivering to ${controller.user?.displayName ?? ''}'),
                Flexible(
                  child: regularDynamic(addressIntoString(controller.user),
                      textColor: MyColor.greyAC, maxLines: 1, textSize: 15.sp),
                ),
              ],
            ),
          ),
          // Spacer(),
          customButton(
            height: 3.h,
            onPressed: () => controller.editAddress(),
            borderColor: MyColor.whiteF2,
            bgColor: MyColor.white,
            textWidget: regularDynamic('Change',
                textSize: 15.sp, textColor: MyColor.black),
          ),
          SizedBox(width: 3.w)
        ],
      ),
    ),
  );
}

// Helper function to manage button colors
Color getPlaceOrderButtonColor(bool hasAddress, bool isVendorOpen,
    num totalAmount, num minimumOrderAmount) {
  if (!hasAddress || !isVendorOpen || totalAmount < minimumOrderAmount) {
    return Colors.grey;
  }
  return MyColor.green616;
}
